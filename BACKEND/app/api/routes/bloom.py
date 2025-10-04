"""
Bloom detection API endpoints
"""

from fastapi import APIRouter, HTTPException, BackgroundTasks, Query, Depends
from typing import List, Optional, Tuple
from datetime import datetime, timedelta
from pydantic import BaseModel, Field
import logging

from app.services.bloom_detector import bloom_detector
from app.services.gee_service import gee_service
from app.database.database import get_db
from sqlalchemy.orm import Session

logger = logging.getLogger(__name__)

router = APIRouter()

# Pydantic models for request/response
class BloomDetectionRequest(BaseModel):
    """Request model for bloom detection"""
    start_date: datetime = Field(..., description="Start date for analysis (YYYY-MM-DD)")
    end_date: datetime = Field(..., description="End date for analysis (YYYY-MM-DD)")
    bbox: List[float] = Field(..., description="Bounding box [min_lon, min_lat, max_lon, max_lat]", min_items=4, max_items=4)
    collection: str = Field(default="MODIS/006/MOD13Q1", description="NASA satellite collection to use")
    detection_method: str = Field(default="ndvi_threshold", description="Detection method")
    ndvi_threshold: Optional[float] = Field(default=0.6, description="NDVI threshold for bloom detection")

class BloomDetectionResponse(BaseModel):
    """Response model for bloom detection"""
    job_id: int
    status: str
    result: Optional[dict] = None
    error: Optional[str] = None
    created_at: datetime
    completed_at: Optional[datetime] = None

class TemporalAnalysisRequest(BaseModel):
    """Request model for temporal analysis"""
    start_date: datetime = Field(..., description="Start date for analysis")
    end_date: datetime = Field(..., description="End date for analysis")
    bbox: List[float] = Field(..., description="Bounding box [min_lon, min_lat, max_lon, max_lat]", min_items=4, max_items=4)
    collection: str = Field(default="MODIS/006/MOD13Q1", description="NASA satellite collection")
    point: Optional[List[float]] = Field(default=None, description="Specific point for time series [lon, lat]", min_items=2, max_items=2)

class BloomHistoryRequest(BaseModel):
    """Request model for bloom history"""
    bbox: List[float] = Field(..., description="Bounding box [min_lon, min_lat, max_lon, max_lat]", min_items=4, max_items=4)
    days_back: int = Field(default=365, description="Number of days to look back", ge=1, le=3650)

@router.post("/detect", response_model=BloomDetectionResponse)
async def detect_blooms(
    request: BloomDetectionRequest,
    background_tasks: BackgroundTasks
):
    """
    Detect bloom areas in a specified region and time period using NASA satellite data
    
    This endpoint uses Google Earth Engine to access NASA satellite data (Landsat, MODIS, VIIRS)
    and detect potential bloom areas based on vegetation indices.
    """
    try:
        # Validate bbox
        if len(request.bbox) != 4:
            raise HTTPException(status_code=400, detail="Bounding box must have 4 coordinates")
        
        min_lon, min_lat, max_lon, max_lat = request.bbox
        
        # Validate coordinate ranges
        if not (-180 <= min_lon <= 180 and -180 <= max_lon <= 180):
            raise HTTPException(status_code=400, detail="Longitude must be between -180 and 180")
        if not (-90 <= min_lat <= 90 and -90 <= max_lat <= 90):
            raise HTTPException(status_code=400, detail="Latitude must be between -90 and 90")
        
        if min_lon >= max_lon or min_lat >= max_lat:
            raise HTTPException(status_code=400, detail="Invalid bounding box coordinates")
        
        # Validate date range
        if request.end_date <= request.start_date:
            raise HTTPException(status_code=400, detail="End date must be after start date")
        
        max_period = timedelta(days=365)
        if request.end_date - request.start_date > max_period:
            raise HTTPException(status_code=400, detail="Analysis period cannot exceed 365 days")
        
        # Check if GEE is available
        if not gee_service.is_available():
            raise HTTPException(status_code=503, detail="Google Earth Engine service not available")
        
        # Run bloom detection
        bbox_tuple = (min_lon, min_lat, max_lon, max_lat)
        result = await bloom_detector.detect_blooms(
            start_date=request.start_date,
            end_date=request.end_date,
            bbox=bbox_tuple,
            collection=request.collection,
            detection_method=request.detection_method
        )
        
        return BloomDetectionResponse(**result)
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in bloom detection: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/collections")
async def get_available_collections():
    """
    Get list of available NASA satellite collections for bloom detection
    
    Returns information about available satellite datasets that can be used
    for bloom detection through Google Earth Engine.
    """
    try:
        if not gee_service.is_available():
            raise HTTPException(status_code=503, detail="Google Earth Engine service not available")
        
        collections = await gee_service.get_available_collections()
        return {
            "collections": collections,
            "total": len(collections),
            "description": "Available NASA satellite collections for bloom detection"
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting collections: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.post("/temporal-analysis")
async def analyze_temporal_patterns(request: TemporalAnalysisRequest):
    """
    Analyze temporal patterns of vegetation for bloom detection
    
    This endpoint analyzes NDVI time series data to detect seasonal bloom patterns
    and identify peak bloom periods.
    """
    try:
        # Validate bbox
        if len(request.bbox) != 4:
            raise HTTPException(status_code=400, detail="Bounding box must have 4 coordinates")
        
        min_lon, min_lat, max_lon, max_lat = request.bbox
        bbox_tuple = (min_lon, min_lat, max_lon, max_lat)
        
        # Validate point if provided
        point_tuple = None
        if request.point:
            if len(request.point) != 2:
                raise HTTPException(status_code=400, detail="Point must have 2 coordinates [lon, lat]")
            point_lon, point_lat = request.point
            if not (-180 <= point_lon <= 180 and -90 <= point_lat <= 90):
                raise HTTPException(status_code=400, detail="Invalid point coordinates")
            point_tuple = (point_lon, point_lat)
        
        # Validate date range
        if request.end_date <= request.start_date:
            raise HTTPException(status_code=400, detail="End date must be after start date")
        
        max_period = timedelta(days=365 * 3)  # 3 years max for temporal analysis
        if request.end_date - request.start_date > max_period:
            raise HTTPException(status_code=400, detail="Analysis period cannot exceed 3 years")
        
        # Check if GEE is available
        if not gee_service.is_available():
            raise HTTPException(status_code=503, detail="Google Earth Engine service not available")
        
        # Perform temporal analysis
        result = await gee_service.analyze_temporal_patterns(
            collection=request.collection,
            start_date=request.start_date,
            end_date=request.end_date,
            bbox=bbox_tuple,
            point=point_tuple
        )
        
        if "error" in result:
            raise HTTPException(status_code=500, detail=result["error"])
        
        return {
            "analysis_type": "temporal_patterns",
            "collection": request.collection,
            "period": f"{request.start_date.strftime('%Y-%m-%d')} to {request.end_date.strftime('%Y-%m-%d')}",
            "analysis_area": bbox_tuple,
            "analysis_point": point_tuple,
            "results": result,
            "generated_at": datetime.utcnow().isoformat()
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in temporal analysis: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.post("/history")
async def get_bloom_history(request: BloomHistoryRequest):
    """
    Get historical bloom detection data for a region
    
    Returns bloom detection history from the database for the specified area
    and time period.
    """
    try:
        # Validate bbox
        if len(request.bbox) != 4:
            raise HTTPException(status_code=400, detail="Bounding box must have 4 coordinates")
        
        min_lon, min_lat, max_lon, max_lat = request.bbox
        bbox_tuple = (min_lon, min_lat, max_lon, max_lat)
        
        # Get bloom history
        history = await bloom_detector.get_bloom_history(
            bbox=bbox_tuple,
            days_back=request.days_back
        )
        
        return {
            "analysis_type": "bloom_history",
            "area": bbox_tuple,
            "period_days": request.days_back,
            "history": history,
            "generated_at": datetime.utcnow().isoformat()
        }
        
    except Exception as e:
        logger.error(f"Error getting bloom history: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/status/{job_id}")
async def get_job_status(job_id: int):
    """
    Get the status of a bloom detection job
    
    Returns the current status and results of a bloom detection job.
    """
    try:
        from app.database.models import AnalysisJob
        from app.database.database import SessionLocal
        
        db = SessionLocal()
        try:
            job = db.query(AnalysisJob).filter(AnalysisJob.id == job_id).first()
            if not job:
                raise HTTPException(status_code=404, detail="Job not found")
            
            return {
                "job_id": job.id,
                "job_type": job.job_type,
                "status": job.status,
                "parameters": job.parameters,
                "result_data": job.result_data,
                "error_message": job.error_message,
                "created_at": job.created_at.isoformat(),
                "started_at": job.started_at.isoformat() if job.started_at else None,
                "completed_at": job.completed_at.isoformat() if job.completed_at else None
            }
        finally:
            db.close()
            
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting job status: {e}")
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")

@router.get("/health")
async def health_check():
    """
    Health check for bloom detection service
    
    Returns the status of the bloom detection service and its dependencies.
    """
    try:
        gee_available = gee_service.is_available()
        
        return {
            "service": "bloom_detection",
            "status": "healthy" if gee_available else "degraded",
            "google_earth_engine": "available" if gee_available else "unavailable",
            "timestamp": datetime.utcnow().isoformat()
        }
        
    except Exception as e:
        logger.error(f"Error in health check: {e}")
        return {
            "service": "bloom_detection",
            "status": "unhealthy",
            "error": str(e),
            "timestamp": datetime.utcnow().isoformat()
        }
