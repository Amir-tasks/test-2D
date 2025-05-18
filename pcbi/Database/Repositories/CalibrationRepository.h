#ifndef CALIBRATION_REPOSITORY_HPP
#define CALIBRATION_REPOSITORY_HPP

#include <pqxx/pqxx>
#include <stdlib.h>
#include <iostream>
#include <string>
#include <shared_mutex>
#include <memory>


/*

   Column   |           Type           | Collation | Nullable |             Default
------------+--------------------------+-----------+----------+----------------------------------
 min_obj_x    | integer                  |           | not null |
 max_obj_x    | integer                  |           | not null |
 min_obj_y    | integer                  |           | not null |
 max_obj_y    | integer                  |           | not null |
 image_scale  | float                    |           | not null |

*/


#define TABLE_POSITIONCALIBRATION "position_calibration"
#define COLUMN_MIN_OBJ_X "min_obj_x"
#define COLUMN_MAX_OBJ_X "max_obj_x"
#define COLUMN_MIN_OBJ_Y "min_obj_y"
#define COLUMN_MAX_OBJ_Y "max_obj_y"
#define COLUMN_IMAGE_SCALE "image_scale"

struct PositionCalibration{
    int Min_obj_x;
    int Max_obj_x;
    int Min_obj_y;
    int Max_obj_y ;
    float Image_scale;
};




/*

   Column   |           Type           | Collation | Nullable |             Default
------------+--------------------------+-----------+----------+----------------------------------
 Obj_offset          | integer         |           | not null |
 Det_offset          | integer         |           | not null |
 Det_width           | integer         |           | not null |
 Det_height          | integer         |           | not null |
 Det_calib_width     | integer         |           | not null |
 Det_calib_height    | integer         |           | not null |

*/


#define TABLE_AUTOMATIONCALIBRATION "automation"
#define COLUMN_OBJOFFSET "Obj_offset"
#define COLUMN_DETOFFSET "Det_offset"
#define COLUMN_DETWIDTH "Det_width"
#define COLUMN_DETHEIGHT "Det_height"
#define COLUMN_DETCALIBWIDTH "Det_calib_width"
#define COLUMN_DETCALIBHEIGHT "Det_calib_height"

struct AutomationCalibration{
    int Obj_offset;
    int Det_offset;
    int Det_width;
    int Det_height;
    int Det_calib_width ;
    int Det_calib_height ;
};




/*type SphericalMat struct {
    Fx         float64 `gorm:"fx"`
    C1R2       float64 `gorm:"c1_r2"`
    Cx         float64 `gorm:"cx"`
    C2R1       float64 `gorm:"c2_r1"`
    Fy         float64 `gorm:"fy"`
    Cy         float64 `gorm:"cy"`
    C3R1       float64 `gorm:"c3_r1"`
    C3R2       float64 `gorm:"c3_r2"`
    C3R3       float64 `gorm:"c3_r3"`
    CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`    }*/


#define TABLE_SPHERICALMATCALIBRATION "spherical_mat"
#define COLUMN_FX "fx"
#define COLUMN_C1R2 "c1_r2"
#define COLUMN_CX "cx"
#define COLUMN_C2R1 "c2_r1"
#define COLUMN_FY "fy"
#define COLUMN_CY "cy"
#define COLUMN_C3R1 "c3_r1"
#define COLUMN_C3R2 "c3_r2"
#define COLUMN_C3R3 "c3_r3"
#define COLUMN_CAMERATYPE "camera_type"

struct SphericalmatCalibration{
    float Fx;
    float C1R2;
    float Cx;
    float C2R1;
    float Fy ;
    float Cy ;
    float C3R1;
    float C3R2;
    float C3R3 ;
    int CameraType ;
};



#define TABLE_SPHERICALMATCALIBRATION_VISIBLE "spherical_mat_visible"
#define COLUMN_FX_VISIBLE "fx"
#define COLUMN_C1R2_VISIBLE "c1_r2"
#define COLUMN_CX_VISIBLE "cx"
#define COLUMN_C2R1_VISIBLE "c2_r1"
#define COLUMN_FY_VISIBLE "fy"
#define COLUMN_CY_VISIBLE "cy"
#define COLUMN_C3R1_VISIBLE "c3_r1"
#define COLUMN_C3R2_VISIBLE "c3_r2"
#define COLUMN_C3R3_VISIBLE "c3_r3"
#define COLUMN_CAMERATYPE_VISIBLE "camera_type"

struct SphericalmatVisibleCalibration{
    float Fx;
    float C1R2;
    float Cx;
    float C2R1;
    float Fy ;
    float Cy ;
    float C3R1;
    float C3R2;
    float C3R3 ;
    int CameraType ;
};





/*        type CropRegion struct {
            TopLeftX     int32  `gorm:"top_left_x"`
            TopLeftY     int32  `gorm:"top_left_y"`
            BottomRightX int32  `gorm:"bottom_right_x"`
            BottomRightY int32  `gorm:"bottom_right_y"`
            CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`
        }*/

#define TABLE_CROPREGIONCALIBRATION_VISIBLE "crop_region_visible"
#define COLUMN_TOPLEFTX_VISIBLE "top_left_x"
#define COLUMN_TOPLEFTY_VISIBLE "top_left_y"
#define COLUMN_BOTTOMRIGHTX_VISIBLE "bottom_right_x"
#define COLUMN_BOTTOMRIGHTY_VISIBLE "bottom_right_y"
#define COLUMN_CAMERATYPE_VISIBLE "camera_type"

struct CropRegionVisibleCalibration{
    int TopLeftX ;
    int TopLeftY;
    int BottomRightX;
    int BottomRightY ;
    int CameraType ;
};

#define TABLE_CROPREGIONCALIBRATION "crop_region"
#define COLUMN_TOPLEFTX "top_left_x"
#define COLUMN_TOPLEFTY "top_left_y"
#define COLUMN_BOTTOMRIGHTX "bottom_right_x"
#define COLUMN_BOTTOMRIGHTY "bottom_right_y"
#define COLUMN_CAMERATYPE "camera_type"

struct CropRegionCalibration{
    int TopLeftX ;
    int TopLeftY;
    int BottomRightX;
    int BottomRightY ;
    int CameraType ;
};





/*            type Perspective struct {
                TopLeftX     int32     `gorm:"top_left_x; NOT NULL; DEFAULT: 0"`
                TopLeftY     int32     `gorm:"top_left_y; NOT NULL; DEFAULT: 0"`
                TopRightX    int32     `gorm:"top_right_x; NOT NULL; DEFAULT: 0"`
                TopRightY    int32     `gorm:"top_right_y; NOT NULL; DEFAULT: 0"`
                BottomLeftX  int32     `gorm:"bottom_left_x; NOT NULL; DEFAULT: 0"`
                BottomLeftY  int32     `gorm:"bottom_left_y; NOT NULL; DEFAULT: 0"`
                BottomRightX int32     `gorm:"bottom_right_x; NOT NULL; DEFAULT: 0"`
                BottomRightY int32     `gorm:"bottom_right_y; NOT NULL; DEFAULT: 0"`
                CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`            }*/

#define TABLE_PERSPECTIVECALIBRATION "perspective"
#define COLUMN_TOPLEFTX "top_left_x"
#define COLUMN_TOPLEFTY "top_left_y"
#define COLUMN_TOPRIGHTX "top_right_x"
#define COLUMN_TOPRIGHTY "top_right_y"
#define COLUMN_BOTTOMLEFTX "bottom_left_x"
#define COLUMN_BOTTOMLEFTY "bottom_left_y"
#define COLUMN_BOTTOMRIGHTX "bottom_right_x"
#define COLUMN_BOTTOMRIGHTY "bottom_right_y"
#define COLUMN_CAMERATYPE "camera_type"
#define COLUMN_ACTIVE "active"

struct PerspectiveCalibration{
    int TopLeftX ;
    int TopLeftY;
    int TopRightX;
    int TopRightY ;
    int BottomLeftX ;
    int BottomLeftY;
    int BottomRightX;
    int BottomRightY ;
    int CameraType ;
};


#define TABLE_PERSPECTIVECALIBRATION_VISIBLE "perspective_visible"
#define COLUMN_TOPLEFTX_VISIBLE "top_left_x"
#define COLUMN_TOPLEFTY_VISIBLE "top_left_y"
#define COLUMN_TOPRIGHTX_VISIBLE "top_right_x"
#define COLUMN_TOPRIGHTY_VISIBLE "top_right_y"
#define COLUMN_BOTTOMLEFTX_VISIBLE "bottom_left_x"
#define COLUMN_BOTTOMLEFTY_VISIBLE "bottom_left_y"
#define COLUMN_BOTTOMRIGHTX_VISIBLE "bottom_right_x"
#define COLUMN_BOTTOMRIGHTY_VISIBLE "bottom_right_y"
#define COLUMN_CAMERATYPE_VISIBLE "camera_type"
#define COLUMN_ACTIVE_VISIBLE  "active"

struct PerspectiveVisibleCalibration{
    int TopLeftX ;
    int TopLeftY;
    int TopRightX;
    int TopRightY ;
    int BottomLeftX ;
    int BottomLeftY;
    int BottomRightX;
    int BottomRightY ;
    int CameraType ;
};







/*        type RotationFlip struct {
            Rotate     int `gorm:"rotate"`
            FlipH      bool   `gorm:"flip_h"`
            FlipV      bool   `gorm:"flip_v"`
            CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`        }*/

#define TABLE_ROTATIONFLIPCALIBRATION_VISIBLE "rotation_flip_visible"
#define COLUMN_ROTATE_VISIBLE "rotate"
#define COLUMN_FLIPH_VISIBLE "flip_h"
#define COLUMN_FLIPV_VISIBLE "flip_v"
#define COLUMN_CAMERATYPE_VISIBLE "camera_type"

struct RotationFlipVisibleCalibration{
    int Rotate ;
    bool FlipH;
    bool FlipV;
    int CameraType ;
};

#define TABLE_ROTATIONFLIPCALIBRATION "rotation_flip"
#define COLUMN_ROTATE "rotate"
#define COLUMN_FLIPH "flip_h"
#define COLUMN_FLIPV "flip_v"
#define COLUMN_CAMERATYPE "camera_type"

struct RotationFlipCalibration{
    int Rotate ;
    bool FlipH;
    bool FlipV;
    int CameraType ;
};



//type distortionCoef struct {
//    ID         uint      `gorm:"primarykey  NOT NULL"`
//    K1         float64 `gorm:"k1"`
//    K2         float64 `gorm:"k2"`
//    K3         float64 `gorm:"k3"`
//    P1         float64 `gorm:"p1"`
//    P2         float64 `gorm:"p2"`
//    CameraType  int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`
//}
#define TABLE_DISTROTIONCOEFCALIBRATION "distortion_coef"
#define COLUMN_K1 "k1"
#define COLUMN_K2 "k2"
#define COLUMN_K3 "k3"
#define COLUMN_P1 "p1"
#define COLUMN_P2 "p2"
#define COLUMN_CAMERATYPE "camera_type"

struct DistortionCoefCalibration{
    float  K1 ;
    float K2;
    float K3;
    float P1;
    float P2;
    int CameraType ;
};

#define TABLE_AUTOMATICSHOTINGCALIBRATION "automatic_shoting_calibration"
#define COLUMN_XOFSET "x_ofset"
#define COLUMN_YOFSET "y_ofset"
#define COLUMN_DETECTORWIDTH "detector_width"
#define COLUMN_DETECTORHEIGHT "detector_height"
#define COLUMN_OBJECTOFSET "object_ofset"
#define COLUMN_X1 "x1"
#define COLUMN_Y1 "y1"
#define COLUMN_X2 "x2"
#define COLUMN_Y2 "y2"
#define COLUMN_X3 "x3"
#define COLUMN_Y3 "y3"
#define COLUMN_X4 "x4"
#define COLUMN_Y4 "y4"
#define COLUMN_REGIONAME "region_name"

struct AutomaticShotingCoefCalibration{
    int xOfset;
    int yOfset;
    int detectorWidth;
    int detectorHeight;
    int objectOfset;
    int x1,y1,x2,y2,x3,y3,x4,y4;
    std::string regionName ;
};

#define TABLE_LOCATIONCALIBRATION "location_calibration"
#define COLUMN_MINOBJECTX "min_object_x"
#define COLUMN_MINOBJECTY "min_object_y"
#define COLUMN_MAXOBJECTX "max_object_x"
#define COLUMN_MAXOBJECTY "max_object_y"
#define COLUMN_OBJECTX "object_x"
#define COLUMN_OBJECTY "object_y"
#define COLUMN_AX "ax"
#define COLUMN_BX "bx"
#define COLUMN_AY "ay"
#define COLUMN_BY "by"

struct LocationcoefCalibration{
    int MinObjectX;
    int MinObjectY;
    int MaxObjectX;
    int MaxObjectY;
    int ObjectX;
    int ObjectY;
    int AX ;
    int BX ;
    int AY ;
    int BY ;
};




#define TABLE_DETECTOR_TYPE "detector_type"
#define COLUMN_TYPE "type"
#define COLUMN_BINNIG "binning"

struct DetectorTypeCalibration{
    std::string type;
    int binning ;
};

#define TABLE_DEBUG_MODE "debug_mode"
#define COLUMN_MODE "mode"

struct DebugModeCalibration{
    bool mode ;
};

#define TABLE_DISTROTIONCOEFCALIBRATION_VISIBLE "distortion_coef_visible"
#define COLUMN_K1_VISIBLE "k1"
#define COLUMN_K2_VISIBLE "k2"
#define COLUMN_K3_VISIBLE "k3"
#define COLUMN_P1_VISIBLE "p1"
#define COLUMN_P2_VISIBLE "p2"
#define COLUMN_CAMERATYPE_VISIBLE "camera_type"

struct DistortionCoefVisibleCalibration{
    float  K1 ;
    float K2;
    float K3;
    float P1;
    float P2;
    int CameraType ;
};



#define TABLE_HOMING "homing"
#define COLUMN_PNAME "p_name"
#define COLUMN_TABLEX "x_homing"
#define COLUMN_TABLEY "y_homing"
#define COLUMN_TABLEZ "z_homing"
#define COLUMN_TABLES "s_homing"
#define COLUMN_TABLET "t_homing"
#define COLUMN_TABLESZ "sz_homing"
#define COLUMN_TABLEDZ "dz_homing"

struct HomingCalibration{
    std::string pName ;
    int xHoming;
    int yHoming;
    int zHoming;
    int sHoming;
    int tHoming;
    int szHoming;
    int dzHoming;
};

#define TABLE_MINLIMITATIONS "minlimitations"
#define COLUMN_PNAME "p_name"
#define COLUMN_TABLE_XMIN "x_min"
#define COLUMN_TABLE_YMIN "y_min"
#define COLUMN_TABLE_ZMIN "z_min"
#define COLUMN_TABLE_SMIN "s_min"
#define COLUMN_TABLE_TMIN "t_min"
#define COLUMN_TABLE_SZMIN "sz_min"
#define COLUMN_TABLE_DZMIN "dz_min"
#define COLUMN_TABLE_VOLMIN "vol_min"
#define COLUMN_TABLE_CURMIN "cur_min"

struct MinLimitations{
    std::string pName ;
    int xMin;
    int yMin;
    int zMin;
    int sMin;
    int tMin;
    int szMin;
    int dzMin;
    int volMin;
    int curMin;
};

#define TABLE_MAXLIMITATIONS "maxlimitations"
#define COLUMN_PNAME "p_name"
#define COLUMN_TABLE_XMAX "x_max"
#define COLUMN_TABLE_YMAX "y_max"
#define COLUMN_TABLE_ZMAX "z_max"
#define COLUMN_TABLE_SMAX "s_max"
#define COLUMN_TABLE_TMAX "t_max"
#define COLUMN_TABLE_SZMAX "sz_max"
#define COLUMN_TABLE_DZMAX "dz_max"
#define COLUMN_TABLE_VOLMAX "vol_max"
#define COLUMN_TABLE_CURMAX "cur_max"

struct MaxLimitations{
    std::string pName ;
    int xMax;
    int yMax;
    int zMax;
    int sMax;
    int tMax;
    int szMax;
    int dzMax;
    int volMax;
    int curMax;
};


#define TABLE_PLUGINS "plugins"
#define COLUMN_PLUG "plug"

struct Plugins{
    std::string Plug;
};

class CalibrationRepository
{

private:
    std::shared_ptr<pqxx::connection> conn;

public:
    CalibrationRepository (std::shared_ptr<pqxx::connection> conn);

    void UpdatePositionCalibration (PositionCalibration positioncalibration);
    void UpdateAutomationCalibration (AutomationCalibration automationcalibration);
    void UpdateSphericalmatCalibration (SphericalmatCalibration sphericalmatcalibration);
    void UpdateSphericalmatVisibleCalibration (SphericalmatVisibleCalibration sphericalmatvisiblecalibration);
    void UpdateCropRegionCalibration (CropRegionCalibration cropregioncalibration);
    void UpdateCropRegionVisibleCalibration (CropRegionVisibleCalibration cropregionvisiblecalibration);
    void UpdatePerspectiveCalibration (PerspectiveCalibration perspectivecalibration);
    void UpdatePerspectiveVisibleCalibration (PerspectiveVisibleCalibration perspectivevisiblecalibration);
    void UpdateRotationFlipCalibration (RotationFlipCalibration rotationflipcalibration);
    void UpdateRotationFlipVisibleCalibration (RotationFlipVisibleCalibration rotationflivisiblepcalibration);
    void UpdateDistortionCoefCalibration (DistortionCoefCalibration distortioncoefcalibration);
    void UpdateDistortionCoefVisibleCalibration (DistortionCoefVisibleCalibration distortioncoefvisiblecalibration);
    void InsertAutomaticShotingCoefCalibration(AutomaticShotingCoefCalibration automaticshotingcoefcalibration) ;
    void DeleteAutomaticShotingCoefCalibration(std::string region_name) ;
    void UpdateLocationCoefCalibration(LocationcoefCalibration locationcoefcalibration) ;
    void UpdateDetectorTypeCalibration(DetectorTypeCalibration detectortypecalibration) ;
    void UpdateDebugModeCalibration(DebugModeCalibration debugmodecalibration) ;
    void UpdatePlugins(Plugins plugins) ;
    void UpdateHomingCalibration (HomingCalibration homingcalibration);
    void UpdateMinlimitationsCalibration (MinLimitations minlimitations);
    void UpdateMaxlimitationsCalibration (MaxLimitations maxlimitations);
    std::shared_ptr<PositionCalibration> GetPositionCalibration();
    std::shared_ptr<AutomationCalibration> GetAutomationCalibration();
    std::shared_ptr<SphericalmatCalibration> GetSphericalmatCalibration(int cameratype);
    std::shared_ptr<SphericalmatVisibleCalibration> GetSphericalmatVisibleCalibration(int cameratype);
    std::shared_ptr<CropRegionCalibration>  GetCropRegionCalibration(int cameratype);
    std::shared_ptr<CropRegionVisibleCalibration>  GetCropRegionVisibleCalibration(int cameratype);
    std::shared_ptr<PerspectiveCalibration> GetPerspectiveCalibration(int cameratype);
    std::shared_ptr<PerspectiveVisibleCalibration> GetPerspectiveVisibleCalibration(int cameratype);
    std::shared_ptr<RotationFlipCalibration> GetRotationFlipCalibration(int cameratype);
    std::shared_ptr<RotationFlipVisibleCalibration> GetRotationFlipVisibleCalibration(int cameratype);
    std::shared_ptr<DistortionCoefCalibration> GetDistortionCoefCalibration(int cameratype);
    std::shared_ptr<DistortionCoefVisibleCalibration> GetDistortionCoefVisibleCalibration(int cameratype);
    std::vector<std::shared_ptr<AutomaticShotingCoefCalibration>> GetAutomaticShotingCoefCalibration() ;
    std::shared_ptr<LocationcoefCalibration> GetLocationCoefCalibration() ;
    std::shared_ptr<DetectorTypeCalibration> GetDetectorTypeCalibration() ;
    std::shared_ptr<DebugModeCalibration> GetDebugModeCalibration() ;
    std::shared_ptr<Plugins> GetPlugins() ;
    std::shared_ptr<HomingCalibration>   GetHomingCalibration(std::string pName);
    std::shared_ptr<MinLimitations>   GetMinlimitationsCalibration(std::string pName);
    std::shared_ptr<MaxLimitations>   GetMaxlimitationsCalibration(std::string pName);
};


#endif
