#include "pcbi/Database/Repositories/CalibrationRepository.h"


CalibrationRepository::CalibrationRepository(std::shared_ptr<pqxx::connection> conn)
{
    this->conn = conn;
}

//***********************************************************************************************************************************************************

void  CalibrationRepository::UpdatePositionCalibration (PositionCalibration positioncalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_POSITIONCALIBRATION );
    W.exec("INSERT INTO " TABLE_POSITIONCALIBRATION " VALUES (" + std::to_string(positioncalibration.Min_obj_x) + "," + std::to_string(positioncalibration.Max_obj_x) + ","
                                                                + std::to_string(positioncalibration.Min_obj_y) + "," + std::to_string(positioncalibration.Max_obj_y) + ","
                                                                + std::to_string(positioncalibration.Image_scale) + ")");
    W.commit();
    conn->disconnect();
}


std::shared_ptr<PositionCalibration> CalibrationRepository::GetPositionCalibration()
{
    pqxx::nontransaction n(*conn.get());


    pqxx::result p(n.exec("SELECT " COLUMN_MIN_OBJ_X ", " COLUMN_MAX_OBJ_X ", " COLUMN_MIN_OBJ_Y ", " COLUMN_MAX_OBJ_Y ", " COLUMN_IMAGE_SCALE " FROM " TABLE_POSITIONCALIBRATION ));

    std::shared_ptr<PositionCalibration> positioncalibration = nullptr;
    positioncalibration = std::make_shared<PositionCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        positioncalibration->Min_obj_x = p[0][0].as<int>();
        positioncalibration->Max_obj_x = p[0][1].as<int>();
        positioncalibration->Min_obj_y = p[0][2].as<int>();
        positioncalibration->Max_obj_y = p[0][3].as<int>();
        positioncalibration->Image_scale = p[0][4].as<float>();
    }
    return positioncalibration;
}



//***********************************************************************************************************************************************************

void  CalibrationRepository::UpdateHomingCalibration(HomingCalibration homingcalibration){
    pqxx::work W(*conn.get());

    W.exec("UPDATE " TABLE_HOMING " SET "  COLUMN_TABLEX  " = " + std::to_string(homingcalibration.xHoming) + ","
                                           COLUMN_TABLEY  " = " + std::to_string(homingcalibration.yHoming) + ","
                                           COLUMN_TABLEZ  " = " + std::to_string(homingcalibration.zHoming) + ","
                                           COLUMN_TABLES  " = " + std::to_string(homingcalibration.sHoming) + ","
                                           COLUMN_TABLET  " = " + std::to_string(homingcalibration.tHoming) + ","
                                           COLUMN_TABLESZ " = " + std::to_string(homingcalibration.szHoming) + ","
                                           COLUMN_TABLEDZ " = " + std::to_string(homingcalibration.dzHoming) +
                                 " WHERE " COLUMN_PNAME   " = '" + homingcalibration.pName + "'");


    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateMinlimitationsCalibration(MinLimitations minlimitations)
{
    pqxx::work W(*conn.get());

    W.exec("UPDATE " TABLE_MINLIMITATIONS " SET "  COLUMN_TABLE_XMIN   " = " + std::to_string(minlimitations.xMin) + ","
                                                   COLUMN_TABLE_YMIN   " = " + std::to_string(minlimitations.yMin) + ","
                                                   COLUMN_TABLE_ZMIN   " = " + std::to_string(minlimitations.zMin) + ","
                                                   COLUMN_TABLE_SMIN   " = " + std::to_string(minlimitations.sMin) + ","
                                                   COLUMN_TABLE_TMIN   " = " + std::to_string(minlimitations.tMin) + ","
                                                   COLUMN_TABLE_SZMIN  " = " + std::to_string(minlimitations.szMin) + ","
                                                   COLUMN_TABLE_DZMIN  " = " + std::to_string(minlimitations.dzMin) + ","
                                                   COLUMN_TABLE_VOLMIN " = " + std::to_string(minlimitations.volMin) + ","
                                                   COLUMN_TABLE_CURMIN " = " + std::to_string(minlimitations.curMin) +
                                         " WHERE " COLUMN_PNAME        " = '" + minlimitations.pName +"'");

    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateMaxlimitationsCalibration(MaxLimitations maxlimitations)
{
    pqxx::work W(*conn.get());

    W.exec("UPDATE " TABLE_MAXLIMITATIONS  " SET " COLUMN_TABLE_XMAX   " = " + std::to_string(maxlimitations.xMax) + ","
                                                   COLUMN_TABLE_YMAX   " = " + std::to_string(maxlimitations.yMax) + ","
                                                   COLUMN_TABLE_ZMAX   " = " + std::to_string(maxlimitations.zMax) + ","
                                                   COLUMN_TABLE_SMAX   " = " + std::to_string(maxlimitations.sMax) + ","
                                                   COLUMN_TABLE_TMAX   " = " + std::to_string(maxlimitations.tMax) + ","
                                                   COLUMN_TABLE_SZMAX  " = " + std::to_string(maxlimitations.szMax) + ","
                                                   COLUMN_TABLE_DZMAX  " = " + std::to_string(maxlimitations.dzMax) + ","
                                                   COLUMN_TABLE_VOLMAX " = " + std::to_string(maxlimitations.volMax) + ","
                                                   COLUMN_TABLE_CURMAX " = " + std::to_string(maxlimitations.curMax) +
                                         " WHERE " COLUMN_PNAME        " = '" + maxlimitations.pName +"'");

    W.commit();
    conn->disconnect();
}


std::shared_ptr<HomingCalibration> CalibrationRepository::GetHomingCalibration(std::string pName)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT * FROM " TABLE_HOMING " WHERE " COLUMN_PNAME " = '" + pName + "'"));

    std::shared_ptr<HomingCalibration> homingcalibration = nullptr;
    homingcalibration = std::make_shared<HomingCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        homingcalibration->pName = p[0][0].as<std::string>() ;
        homingcalibration->xHoming = p[0][1].as<int>();
        homingcalibration->yHoming = p[0][2].as<int>();
        homingcalibration->zHoming = p[0][3].as<int>();
        homingcalibration->sHoming = p[0][4].as<int>();
        homingcalibration->tHoming = p[0][5].as<int>();
        homingcalibration->szHoming = p[0][6].as<int>();
        homingcalibration->dzHoming = p[0][7].as<int>();
    }
    return homingcalibration;
}

std::shared_ptr<MinLimitations> CalibrationRepository::GetMinlimitationsCalibration(std::string pName)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT * FROM " TABLE_MINLIMITATIONS " WHERE " COLUMN_PNAME " = '" + pName + "'"));

    std::shared_ptr<MinLimitations> minlimitations = nullptr;
    minlimitations = std::make_shared<MinLimitations>();
    //Query result to model
    if (p.empty()==false)
    {
        minlimitations->pName = p[0][0].as<std::string>() ;
        minlimitations->xMin = p[0][1].as<int>();
        minlimitations->yMin = p[0][2].as<int>();
        minlimitations->zMin = p[0][3].as<int>();
        minlimitations->sMin = p[0][4].as<int>();
        minlimitations->tMin = p[0][5].as<int>();
        minlimitations->szMin = p[0][6].as<int>();
        minlimitations->dzMin = p[0][7].as<int>();
        minlimitations->volMin = p[0][8].as<int>();
        minlimitations->curMin = p[0][9].as<int>();
    }
    return minlimitations;
}

std::shared_ptr<MaxLimitations> CalibrationRepository::GetMaxlimitationsCalibration(std::string pName)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT * FROM " TABLE_MAXLIMITATIONS " WHERE " COLUMN_PNAME " = '" + pName + "'"));

    std::shared_ptr<MaxLimitations> maxlimitations = nullptr;
    maxlimitations = std::make_shared<MaxLimitations>();
    //Query result to model
    if (p.empty()==false)
    {
        maxlimitations->pName = p[0][0].as<std::string>() ;
        maxlimitations->xMax = p[0][1].as<int>();
        maxlimitations->yMax = p[0][2].as<int>();
        maxlimitations->zMax = p[0][3].as<int>();
        maxlimitations->sMax = p[0][4].as<int>();
        maxlimitations->tMax = p[0][5].as<int>();
        maxlimitations->szMax = p[0][6].as<int>();
        maxlimitations->dzMax = p[0][7].as<int>();
        maxlimitations->volMax = p[0][8].as<int>();
        maxlimitations->curMax = p[0][9].as<int>();
    }
    return maxlimitations;
}


//***********************************************************************************************************************************************************

void  CalibrationRepository::UpdateAutomationCalibration(AutomationCalibration automationcalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_AUTOMATIONCALIBRATION );
    W.exec("INSERT INTO " TABLE_AUTOMATIONCALIBRATION " VALUES( " + std::to_string(automationcalibration.Obj_offset) + "," + std::to_string(automationcalibration.Det_offset) + ","
                                                              + std::to_string(automationcalibration.Det_width) + ","  + std::to_string(automationcalibration.Det_height) + ","
                                                              + std::to_string(automationcalibration.Det_calib_width) + "," + std::to_string(automationcalibration.Det_calib_height)+ ")");
    W.commit();
    conn->disconnect();
}


std::shared_ptr<AutomationCalibration> CalibrationRepository::GetAutomationCalibration()
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_OBJOFFSET ", " COLUMN_DETOFFSET ", " COLUMN_DETWIDTH ", " COLUMN_DETHEIGHT ", " COLUMN_DETCALIBWIDTH ", "
                                    COLUMN_DETCALIBHEIGHT" FROM " TABLE_AUTOMATIONCALIBRATION ));

    std::shared_ptr<AutomationCalibration> automationcalibration = nullptr;
    automationcalibration = std::make_shared<AutomationCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        automationcalibration->Obj_offset = p[0][0].as<int>();
        automationcalibration->Det_offset = p[0][1].as<int>();
        automationcalibration->Det_width = p[0][2].as<int>();
        automationcalibration->Det_height = p[0][3].as<int>();
        automationcalibration->Det_calib_width = p[0][4].as<int>();
        automationcalibration->Det_calib_height = p[0][5].as<int>();
    }
    return automationcalibration;
}


//***********************************************************************************************************************************************************
/*
#define TABLE_SPHERICALMATCALIBRATION "\"sphericalmat\""
#define COLUMN_FX "fx"
#define COLUMN_C1R2 "c1_r2"
#define COLUMN_CX "cx"
#define COLUMN_C2R1 "c2_r1"
#define COLUMN_FY "fy"
#define COLUMN_CY "cy"
#define COLUMN_C3R1 "c3_r1"
#define COLUMN_C3R2 "c3_r2"
#define COLUMN_C3R3 "c3_r3"
#define COLUMN_CAMERATYPE "cameratype"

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
*/


void  CalibrationRepository::UpdateSphericalmatCalibration(SphericalmatCalibration sphericalmatcalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_SPHERICALMATCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(sphericalmatcalibration.CameraType));
    W.exec("INSERT INTO " TABLE_SPHERICALMATCALIBRATION " VALUES( " + std::to_string(sphericalmatcalibration.Fx) + "," + std::to_string(sphericalmatcalibration.C1R2) + ","
                                                              + std::to_string(sphericalmatcalibration.Cx) + ","  + std::to_string(sphericalmatcalibration.C2R1) + ","
                                                              + std::to_string(sphericalmatcalibration.Fy) + "," + std::to_string(sphericalmatcalibration.Cy) + ","
                                                              + std::to_string(sphericalmatcalibration.C3R1) + "," + std::to_string(sphericalmatcalibration.C3R2) + ","
                                                              + std::to_string(sphericalmatcalibration.C3R3) + "," + std::to_string(sphericalmatcalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateSphericalmatVisibleCalibration(SphericalmatVisibleCalibration sphericalmatvisiblecalibration)
{
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_SPHERICALMATCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(sphericalmatvisiblecalibration.CameraType));
    W.exec("INSERT INTO " TABLE_SPHERICALMATCALIBRATION_VISIBLE " VALUES( " + std::to_string(sphericalmatvisiblecalibration.Fx) + "," + std::to_string(sphericalmatvisiblecalibration.C1R2) + ","
                                                              + std::to_string(sphericalmatvisiblecalibration.Cx) + ","  + std::to_string(sphericalmatvisiblecalibration.C2R1) + ","
                                                              + std::to_string(sphericalmatvisiblecalibration.Fy) + "," + std::to_string(sphericalmatvisiblecalibration.Cy) + ","
                                                              + std::to_string(sphericalmatvisiblecalibration.C3R1) + "," + std::to_string(sphericalmatvisiblecalibration.C3R2) + ","
                                                              + std::to_string(sphericalmatvisiblecalibration.C3R3) + "," + std::to_string(sphericalmatvisiblecalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

std::shared_ptr<SphericalmatCalibration> CalibrationRepository::GetSphericalmatCalibration(int cameratype){
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_FX ", " COLUMN_C1R2 ", " COLUMN_CX ", " COLUMN_C2R1 ", " COLUMN_FY ", " COLUMN_CY", " COLUMN_C3R1 ", " COLUMN_C3R2 ", " COLUMN_C3R3
                          ", " COLUMN_CAMERATYPE " FROM " TABLE_SPHERICALMATCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(cameratype)));

    std::shared_ptr<SphericalmatCalibration> sphericalmatcalibration = nullptr;
    sphericalmatcalibration = std::make_shared<SphericalmatCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        sphericalmatcalibration->Fx = p[0][0].as<float>();
        sphericalmatcalibration->C1R2 = p[0][1].as<float>();
        sphericalmatcalibration->Cx = p[0][2].as<float>();
        sphericalmatcalibration->C2R1 = p[0][3].as<float>();
        sphericalmatcalibration->Fy = p[0][4].as<float>();
        sphericalmatcalibration->Cy = p[0][5].as<float>();
        sphericalmatcalibration->C3R1 = p[0][6].as<float>();
        sphericalmatcalibration->C3R2 = p[0][7].as<float>();
        sphericalmatcalibration->C3R3 = p[0][8].as<float>();
        sphericalmatcalibration->CameraType = p[0][9].as<int>();
    }
    return sphericalmatcalibration;
}

std::shared_ptr<SphericalmatVisibleCalibration> CalibrationRepository::GetSphericalmatVisibleCalibration(int cameratype)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_FX_VISIBLE ", " COLUMN_C1R2_VISIBLE ", " COLUMN_CX_VISIBLE ", " COLUMN_C2R1_VISIBLE ", " COLUMN_FY_VISIBLE ", " COLUMN_CY_VISIBLE", " COLUMN_C3R1_VISIBLE ", " COLUMN_C3R2_VISIBLE ", " COLUMN_C3R3_VISIBLE
                          ", " COLUMN_CAMERATYPE_VISIBLE " FROM " TABLE_SPHERICALMATCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cameratype)));

    std::shared_ptr<SphericalmatVisibleCalibration> sphericalmatvisiblecalibration = nullptr;
    sphericalmatvisiblecalibration = std::make_shared<SphericalmatVisibleCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        sphericalmatvisiblecalibration->Fx = p[0][0].as<float>();
        sphericalmatvisiblecalibration->C1R2 = p[0][1].as<float>();
        sphericalmatvisiblecalibration->Cx = p[0][2].as<float>();
        sphericalmatvisiblecalibration->C2R1 = p[0][3].as<float>();
        sphericalmatvisiblecalibration->Fy = p[0][4].as<float>();
        sphericalmatvisiblecalibration->Cy = p[0][5].as<float>();
        sphericalmatvisiblecalibration->C3R1 = p[0][6].as<float>();
        sphericalmatvisiblecalibration->C3R2 = p[0][7].as<float>();
        sphericalmatvisiblecalibration->C3R3 = p[0][8].as<float>();
        sphericalmatvisiblecalibration->CameraType = p[0][9].as<int>();
    }
    return sphericalmatvisiblecalibration;
}



void  CalibrationRepository::UpdateCropRegionCalibration (CropRegionCalibration cropregioncalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_CROPREGIONCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(cropregioncalibration.CameraType));
    W.exec("INSERT INTO " TABLE_CROPREGIONCALIBRATION " VALUES( " + std::to_string(cropregioncalibration.TopLeftX) + "," + std::to_string(cropregioncalibration.TopLeftY) + ","
                                                              + std::to_string(cropregioncalibration.BottomRightX) + ","  + std::to_string(cropregioncalibration.BottomRightY) + ","
                                                              + std::to_string(cropregioncalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateCropRegionVisibleCalibration(CropRegionVisibleCalibration cropregionvisiblecalibration)
{
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_CROPREGIONCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cropregionvisiblecalibration.CameraType));
    W.exec("INSERT INTO " TABLE_CROPREGIONCALIBRATION_VISIBLE " VALUES( " + std::to_string(cropregionvisiblecalibration.TopLeftX) + "," + std::to_string(cropregionvisiblecalibration.TopLeftY) + ","
                                                              + std::to_string(cropregionvisiblecalibration.BottomRightX) + ","  + std::to_string(cropregionvisiblecalibration.BottomRightY) + ","
                                                              + std::to_string(cropregionvisiblecalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

std::shared_ptr<CropRegionCalibration> CalibrationRepository::GetCropRegionCalibration(int cameratype){
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_TOPLEFTX ", " COLUMN_TOPLEFTY ", " COLUMN_BOTTOMRIGHTX ", " COLUMN_BOTTOMRIGHTY ", " COLUMN_CAMERATYPE " FROM " TABLE_CROPREGIONCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(cameratype)));

    std::shared_ptr<CropRegionCalibration> cropregioncalibration = nullptr;
    cropregioncalibration = std::make_shared<CropRegionCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        cropregioncalibration->TopLeftX = p[0][0].as<int>();
        cropregioncalibration->TopLeftY = p[0][1].as<int>();
        cropregioncalibration->BottomRightX = p[0][2].as<int>();
        cropregioncalibration->BottomRightY = p[0][3].as<int>();
        cropregioncalibration->CameraType = p[0][4].as<int>();
    }
    return cropregioncalibration;
}

std::shared_ptr<CropRegionVisibleCalibration> CalibrationRepository::GetCropRegionVisibleCalibration(int cameratype)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_TOPLEFTX_VISIBLE ", " COLUMN_TOPLEFTY_VISIBLE ", " COLUMN_BOTTOMRIGHTX_VISIBLE ", " COLUMN_BOTTOMRIGHTY_VISIBLE ", " COLUMN_CAMERATYPE_VISIBLE " FROM " TABLE_CROPREGIONCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cameratype)));

    std::shared_ptr<CropRegionVisibleCalibration> cropregionvisiblecalibration = nullptr;
    cropregionvisiblecalibration = std::make_shared<CropRegionVisibleCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        cropregionvisiblecalibration->TopLeftX = p[0][0].as<int>();
        cropregionvisiblecalibration->TopLeftY = p[0][1].as<int>();
        cropregionvisiblecalibration->BottomRightX = p[0][2].as<int>();
        cropregionvisiblecalibration->BottomRightY = p[0][3].as<int>();
        cropregionvisiblecalibration->CameraType = p[0][4].as<int>();
    }
    return cropregionvisiblecalibration;
}

/*            type Perspective struct {
                TopLeftX     int32     `gorm:"top_left_x; NOT NULL; DEFAULT: 0"`
                TopLeftY     int32     `gorm:"top_left_y; NOT NULL; DEFAULT: 0"`
                TopRightX    int32     `gorm:"top_right_x; NOT NULL; DEFAULT: 0"`
                TopRightY    int32     `gorm:"top_right_y; NOT NULL; DEFAULT: 0"`
                BottomLeftX  int32     `gorm:"bottom_left_x; NOT NULL; DEFAULT: 0"`
                BottomLeftY  int32     `gorm:"bottom_left_y; NOT NULL; DEFAULT: 0"`
                BottomRightX int32     `gorm:"bottom_right_x; NOT NULL; DEFAULT: 0"`
                BottomRightY int32     `gorm:"bottom_right_y; NOT NULL; DEFAULT: 0"`
                CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`            }

#define TABLE_PERSPECTIVECALIBRATION "\"perspective\""
#define COLUMN_TOPLEFTX "top_left_x"
#define COLUMN_TOPLEFTY "top_left_y"
#define COLUMN_TOPRIGHTX "top_right_x"
#define COLUMN_TOPRIGHTY "top_right_y"
#define COLUMN_BOTTOMLEFTX "bottom_left_x"
#define COLUMN_BOTTOMLEFTY "bottom_left_y"
#define COLUMN_BOTTOMRIGHTX "bottom_right_x"
#define COLUMN_BOTTOMRIGHTY "bottom_right_y"
#define COLUMN_CAMERATYPE "camera_type"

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
*/

void  CalibrationRepository::UpdatePerspectiveCalibration (PerspectiveCalibration perspectivecalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_PERSPECTIVECALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(perspectivecalibration.CameraType));
    W.exec("INSERT INTO " TABLE_PERSPECTIVECALIBRATION " VALUES( " + std::to_string(perspectivecalibration.TopLeftX) + "," + std::to_string(perspectivecalibration.TopLeftY) + ","
                                                                  + std::to_string(perspectivecalibration.TopRightX) + "," + std::to_string(perspectivecalibration.TopRightY) + ","
                                                                  + std::to_string(perspectivecalibration.BottomLeftX) + "," + std::to_string(perspectivecalibration.BottomLeftY) + ","
                                                                  + std::to_string(perspectivecalibration.BottomRightX) + ","  + std::to_string(perspectivecalibration.BottomRightY) + ","
                                                                  + std::to_string(perspectivecalibration.CameraType)+ ","  + std::to_string(1) + ")");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdatePerspectiveVisibleCalibration(PerspectiveVisibleCalibration perspectivevisiblecalibration)
{
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_PERSPECTIVECALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(perspectivevisiblecalibration.CameraType));
    W.exec("INSERT INTO " TABLE_PERSPECTIVECALIBRATION_VISIBLE " VALUES( " + std::to_string(perspectivevisiblecalibration.TopLeftX) + "," + std::to_string(perspectivevisiblecalibration.TopLeftY) + ","
                                                                  + std::to_string(perspectivevisiblecalibration.TopRightX) + "," + std::to_string(perspectivevisiblecalibration.TopRightY) + ","
                                                                  + std::to_string(perspectivevisiblecalibration.BottomLeftX) + "," + std::to_string(perspectivevisiblecalibration.BottomLeftY) + ","
                                                                  + std::to_string(perspectivevisiblecalibration.BottomRightX) + ","  + std::to_string(perspectivevisiblecalibration.BottomRightY) + ","
                                                                  + std::to_string(perspectivevisiblecalibration.CameraType) + "," + std::to_string(1) +")");
    W.commit();
    conn->disconnect();
}

std::shared_ptr<PerspectiveCalibration> CalibrationRepository::GetPerspectiveCalibration(int cameratype){
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_TOPLEFTX ", " COLUMN_TOPLEFTY ", " COLUMN_TOPRIGHTX ", " COLUMN_TOPRIGHTY ", " COLUMN_BOTTOMLEFTX ", " COLUMN_BOTTOMLEFTY ", "
                          COLUMN_BOTTOMRIGHTX ", " COLUMN_BOTTOMRIGHTY ", " COLUMN_CAMERATYPE " FROM " TABLE_PERSPECTIVECALIBRATION
                          " where " COLUMN_CAMERATYPE " = " + std::to_string(cameratype)));

    std::shared_ptr<PerspectiveCalibration> perspectivecalibration = nullptr;
    perspectivecalibration = std::make_shared<PerspectiveCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        perspectivecalibration->TopLeftX = p[0][0].as<int>();
        perspectivecalibration->TopLeftY = p[0][1].as<int>();
        perspectivecalibration->TopRightX = p[0][2].as<int>();
        perspectivecalibration->TopRightY = p[0][3].as<int>();
        perspectivecalibration->BottomLeftX = p[0][4].as<int>();
        perspectivecalibration->BottomLeftY = p[0][5].as<int>();
        perspectivecalibration->BottomRightX = p[0][6].as<int>();
        perspectivecalibration->BottomRightY = p[0][7].as<int>();
        perspectivecalibration->CameraType = p[0][8].as<int>();
    }
    return perspectivecalibration;
}

std::shared_ptr<PerspectiveVisibleCalibration> CalibrationRepository::GetPerspectiveVisibleCalibration(int cameratype)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_TOPLEFTX_VISIBLE ", " COLUMN_TOPLEFTY_VISIBLE ", " COLUMN_TOPRIGHTX_VISIBLE ", " COLUMN_TOPRIGHTY_VISIBLE ", " COLUMN_BOTTOMLEFTX_VISIBLE ", " COLUMN_BOTTOMLEFTY_VISIBLE ", "
                          COLUMN_BOTTOMRIGHTX_VISIBLE ", " COLUMN_BOTTOMRIGHTY_VISIBLE ", " COLUMN_CAMERATYPE_VISIBLE " FROM " TABLE_PERSPECTIVECALIBRATION_VISIBLE
                          " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cameratype)));

    std::shared_ptr<PerspectiveVisibleCalibration> perspectivevisiblecalibration = nullptr;
    perspectivevisiblecalibration = std::make_shared<PerspectiveVisibleCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        perspectivevisiblecalibration->TopLeftX = p[0][0].as<int>();
        perspectivevisiblecalibration->TopLeftY = p[0][1].as<int>();
        perspectivevisiblecalibration->TopRightX = p[0][2].as<int>();
        perspectivevisiblecalibration->TopRightY = p[0][3].as<int>();
        perspectivevisiblecalibration->BottomLeftX = p[0][4].as<int>();
        perspectivevisiblecalibration->BottomLeftY = p[0][5].as<int>();
        perspectivevisiblecalibration->BottomRightX = p[0][6].as<int>();
        perspectivevisiblecalibration->BottomRightY = p[0][7].as<int>();
        perspectivevisiblecalibration->CameraType = p[0][8].as<int>();
    }
    return perspectivevisiblecalibration;
}


//void UpdateRotationFlipCalibration (RotationFlipCalibration rotationflipcalibration);


//std::shared_ptr<RotationFlipCalibration> GetRotationFlipCalibration();
/*        type RotationFlip struct {
            Rotate     int `gorm:"rotate"`
            FlipH      bool   `gorm:"flip_h"`
            FlipV      bool   `gorm:"flip_v"`
            CameraType   int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`        }

#define TABLE_ROTATIONFLIPCALIBRATION "\"rotation_flip\""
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
*/
std::string bootTostring(bool value)
{
    if(value)
       return "true" ;
    return "false" ;
}

void  CalibrationRepository::UpdateRotationFlipCalibration(RotationFlipCalibration rotationflipcalibration){
    pqxx::work W(*conn.get());

    W.exec("DELETE FROM " TABLE_ROTATIONFLIPCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(rotationflipcalibration.CameraType));
    W.exec("INSERT INTO " TABLE_ROTATIONFLIPCALIBRATION " VALUES( " + std::to_string(rotationflipcalibration.Rotate) + "," + bootTostring(rotationflipcalibration.FlipH) + ","
                                                                  + bootTostring(rotationflipcalibration.FlipV) + "," + "1" + "," + std::to_string(rotationflipcalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateRotationFlipVisibleCalibration(RotationFlipVisibleCalibration rotationflivisiblepcalibration)
{
    pqxx::work W(*conn.get());

    W.exec("DELETE FROM " TABLE_ROTATIONFLIPCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(rotationflivisiblepcalibration.CameraType));
    W.exec("INSERT INTO " TABLE_ROTATIONFLIPCALIBRATION_VISIBLE " VALUES( " + std::to_string(rotationflivisiblepcalibration.Rotate) + "," + bootTostring(rotationflivisiblepcalibration.FlipH) + ","
                                                                  + bootTostring(rotationflivisiblepcalibration.FlipV) + "," + "1" + "," + std::to_string(rotationflivisiblepcalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

std::shared_ptr<RotationFlipCalibration> CalibrationRepository::GetRotationFlipCalibration(int cameratype){
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_ROTATE ", " COLUMN_FLIPH ", " COLUMN_FLIPV ", " COLUMN_CAMERATYPE " FROM " TABLE_ROTATIONFLIPCALIBRATION
                          " where " COLUMN_CAMERATYPE " = " + std::to_string(cameratype)));

    std::shared_ptr<RotationFlipCalibration> rotationflipcalibration = nullptr;
    rotationflipcalibration = std::make_shared<RotationFlipCalibration>();
    //Query result to model
    if (p.empty()){
        rotationflipcalibration->Rotate = -1;
        rotationflipcalibration->FlipH = false;
        rotationflipcalibration->FlipV = false;
    }
    else {
        rotationflipcalibration->Rotate = p[0][0].as<int>();
        rotationflipcalibration->FlipH = p[0][1].as<bool>();
        rotationflipcalibration->FlipV = p[0][2].as<bool>();
        rotationflipcalibration->CameraType = p[0][3].as<int>();
    }
    return rotationflipcalibration;
}

std::shared_ptr<RotationFlipVisibleCalibration> CalibrationRepository::GetRotationFlipVisibleCalibration(int cameratype)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_ROTATE_VISIBLE ", " COLUMN_FLIPH_VISIBLE ", " COLUMN_FLIPV_VISIBLE ", " COLUMN_CAMERATYPE_VISIBLE " FROM " TABLE_ROTATIONFLIPCALIBRATION_VISIBLE
                          " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cameratype)));

    std::shared_ptr<RotationFlipVisibleCalibration> rotationflipvisiblecalibration = nullptr;
    rotationflipvisiblecalibration = std::make_shared<RotationFlipVisibleCalibration>();
    //Query result to model
    if (p.empty()){
        rotationflipvisiblecalibration->Rotate = -1;
        rotationflipvisiblecalibration->FlipH = false;
        rotationflipvisiblecalibration->FlipV = false;
    }
    else {
        rotationflipvisiblecalibration->Rotate = p[0][0].as<int>();
        rotationflipvisiblecalibration->FlipH = p[0][1].as<bool>();
        rotationflipvisiblecalibration->FlipV = p[0][2].as<bool>();
        rotationflipvisiblecalibration->CameraType = p[0][3].as<int>();
    }
    return rotationflipvisiblecalibration;
}

//type distortionCoef struct {
//    ID         uint      `gorm:"primarykey  NOT NULL"`
//    K1         float64 `gorm:"k1"`
//    K2         float64 `gorm:"k2"`
//    K3         float64 `gorm:"k3"`
//    P1         float64 `gorm:"p1"`
//    P2         float64 `gorm:"p2"`
//    CameraType  int   `gorm:"camera_type; NOT NULL; DEFAULT: 1"`
//}
//#define TABLE_DISTROTIONCOEFCALIBRATION "\distortion_coef"\""
//#define COLUMN_K1 "k1"
//#define COLUMN_K2 "k2"
//#define COLUMN_K3 "k3"
//#define COLUMN_P1 "p1"
//#define COLUMN_P2 "p2"
//#define COLUMN_CAMERATYPE "camera_type"

//struct DistortionCoefCalibration{
//    int  K1 ;
//    bool K2;
//    bool K3;
//    bool P1;
//    bool P2;
//    int CameraType ;
//};
void  CalibrationRepository::UpdateDistortionCoefCalibration(DistortionCoefCalibration distortioncoefcalibration){
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_DISTROTIONCOEFCALIBRATION " where " COLUMN_CAMERATYPE " = " + std::to_string(distortioncoefcalibration.CameraType));
    W.exec("INSERT INTO " TABLE_DISTROTIONCOEFCALIBRATION " VALUES( " + std::to_string(distortioncoefcalibration.K1) + "," + std::to_string(distortioncoefcalibration.K2) + ","
                                                                  + std::to_string(distortioncoefcalibration.K3) + ","  + std::to_string(distortioncoefcalibration.P1) + ","
                                                                  + std::to_string(distortioncoefcalibration.P2) + ","  + std::to_string(distortioncoefcalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::InsertAutomaticShotingCoefCalibration(AutomaticShotingCoefCalibration automaticshotingcoefcalibration)
{
    pqxx::work W(*conn.get());
//    W.exec("DELETE FROM " TABLE_AUTOMATICSHOTINGCALIBRATION );
    W.exec("INSERT INTO " TABLE_AUTOMATICSHOTINGCALIBRATION " VALUES( "
           + std::to_string(automaticshotingcoefcalibration.xOfset) + ","
           + std::to_string(automaticshotingcoefcalibration.yOfset) + ","
           + std::to_string(automaticshotingcoefcalibration.detectorWidth) + ","
           + std::to_string(automaticshotingcoefcalibration.detectorHeight) + ","
           + std::to_string(automaticshotingcoefcalibration.objectOfset) + ","
           + std::to_string(automaticshotingcoefcalibration.x1) + ","
           + std::to_string(automaticshotingcoefcalibration.y1) + ","
           + std::to_string(automaticshotingcoefcalibration.x2) + ","
           + std::to_string(automaticshotingcoefcalibration.y2) + ","
           + std::to_string(automaticshotingcoefcalibration.x3) + ","
           + std::to_string(automaticshotingcoefcalibration.y3) + ","
           + std::to_string(automaticshotingcoefcalibration.x4) + ","
           + std::to_string(automaticshotingcoefcalibration.y4) + ",'"
           + automaticshotingcoefcalibration.regionName
           + "')");
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::DeleteAutomaticShotingCoefCalibration(std::string region_name)
{
    pqxx::work W(*conn.get()) ;
    W.exec("DELETE FROM " TABLE_AUTOMATICSHOTINGCALIBRATION " WHERE " COLUMN_REGIONAME " = '" + region_name + "'" ) ;
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateLocationCoefCalibration(LocationcoefCalibration locationcoefcalibration)
{
    pqxx::work W(*conn.get());

    if (locationcoefcalibration.MinObjectX == 0 && locationcoefcalibration.MinObjectY == 0 &&
        locationcoefcalibration.MaxObjectX == 0 &&locationcoefcalibration.MaxObjectY == 0 &&
        locationcoefcalibration.ObjectX == 0 && locationcoefcalibration.ObjectY == 0 ) {
        W.exec("UPDATE " TABLE_LOCATIONCALIBRATION " SET "
                 COLUMN_AX " = " +  std::to_string(locationcoefcalibration.AX) + " , "
               + COLUMN_BX " = " +  std::to_string(locationcoefcalibration.BX) + " , "
               + COLUMN_AY " = " + std::to_string(locationcoefcalibration.AY) + " , "
               + COLUMN_BY " = " +  std::to_string(locationcoefcalibration.BY));
    } else {
        W.exec("UPDATE " TABLE_LOCATIONCALIBRATION " SET "
                 COLUMN_MINOBJECTX " = " +  std::to_string(locationcoefcalibration.MinObjectX) + " , "
               + COLUMN_MINOBJECTY " = " +  std::to_string(locationcoefcalibration.MinObjectY) + " , "
               + COLUMN_MAXOBJECTX " = " + std::to_string(locationcoefcalibration.MaxObjectX) + " , "
               + COLUMN_MAXOBJECTY " = " + std::to_string(locationcoefcalibration.MaxObjectY) + " , "
               + COLUMN_OBJECTX " = " + std::to_string(locationcoefcalibration.ObjectX) + " , "
               + COLUMN_OBJECTY " = " +  std::to_string(locationcoefcalibration.ObjectY));
    }
    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdateDetectorTypeCalibration(DetectorTypeCalibration detectortypecalibration)
{
    pqxx::work W(*conn.get());
    if ((detectortypecalibration.type != "") && (detectortypecalibration.binning != 0)) {
        W.exec("update " TABLE_DETECTOR_TYPE " set "
               COLUMN_TYPE " = '" + detectortypecalibration.type + "' ," +
               COLUMN_BINNIG " = " + std::to_string(detectortypecalibration.binning));
    } else if (detectortypecalibration.type != "") {
        W.exec("update " TABLE_DETECTOR_TYPE " set " COLUMN_TYPE " = '" + detectortypecalibration.type +"'");
    } else if (detectortypecalibration.binning != 0) {
        W.exec("update " TABLE_DETECTOR_TYPE " set " COLUMN_BINNIG " = " + std::to_string(detectortypecalibration.binning));
    }

    W.commit();
    conn->disconnect();
}

void CalibrationRepository::UpdatePlugins(Plugins plugins)
{
    pqxx::work W(*conn.get());
    W.exec("update " TABLE_PLUGINS " set " COLUMN_PLUG "='"+ plugins.Plug+"'");
    W.commit();
    conn->disconnect();
}

//void CalibrationRepository::UpdateDebugModeCalibration(DebugModeCalibration debugmodecalibration)
//{
//    pqxx::work W(*conn.get());
//    W.exec("DELETE FROM " TABLE_DEBUG_MODE );
//    W.exec("INSERT INTO " TABLE_DEBUG_MODE " VALUES( "
//                                                                  + std::to_string(debugmodecalibration.mode) + ")");
//    W.commit();
//    conn->disconnect();
//}

void CalibrationRepository::UpdateDistortionCoefVisibleCalibration(DistortionCoefVisibleCalibration distortioncoefvisiblecalibration)
{
    pqxx::work W(*conn.get());
    W.exec("DELETE FROM " TABLE_DISTROTIONCOEFCALIBRATION_VISIBLE " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(distortioncoefvisiblecalibration.CameraType));
    W.exec("INSERT INTO " TABLE_DISTROTIONCOEFCALIBRATION_VISIBLE " VALUES( " + std::to_string(distortioncoefvisiblecalibration.K1) + "," + std::to_string(distortioncoefvisiblecalibration.K2) + ","
                                                                  + std::to_string(distortioncoefvisiblecalibration.K3) + ","  + std::to_string(distortioncoefvisiblecalibration.P1) + ","
                                                                  + std::to_string(distortioncoefvisiblecalibration.P2) + ","  + std::to_string(distortioncoefvisiblecalibration.CameraType)+ ")");
    W.commit();
    conn->disconnect();
}

std::shared_ptr<DistortionCoefCalibration> CalibrationRepository::GetDistortionCoefCalibration(int cameratype){
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_K1 ", " COLUMN_K2 ", " COLUMN_K3 ", " COLUMN_P1 ", " COLUMN_P2 ", " COLUMN_CAMERATYPE " FROM " TABLE_DISTROTIONCOEFCALIBRATION
                          " where " COLUMN_CAMERATYPE " = " + std::to_string(cameratype)));

    std::shared_ptr<DistortionCoefCalibration> distortioncoefcalibration = nullptr;
    distortioncoefcalibration = std::make_shared<DistortionCoefCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        distortioncoefcalibration->K1 = p[0][0].as<float>();
        distortioncoefcalibration->K2 = p[0][1].as<float>();
        distortioncoefcalibration->K3 = p[0][2].as<float>();
        distortioncoefcalibration->P1 = p[0][3].as<float>();
        distortioncoefcalibration->P2 = p[0][4].as<float>();
        distortioncoefcalibration->CameraType = p[0][5].as<int>();
    }
    return distortioncoefcalibration;
}

std::vector<std::shared_ptr<AutomaticShotingCoefCalibration> > CalibrationRepository::GetAutomaticShotingCoefCalibration()
{
    pqxx::nontransaction n(*conn.get());
    pqxx::result p(n.exec("SELECT " COLUMN_XOFSET ", " COLUMN_YOFSET ", " COLUMN_DETECTORWIDTH ", " COLUMN_DETECTORHEIGHT ", "
             COLUMN_OBJECTOFSET ", " COLUMN_X1 ", " COLUMN_Y1 ", " COLUMN_X2 ", " COLUMN_Y2 ", "
             COLUMN_X3 ", " COLUMN_Y3 ", " COLUMN_X4 ", " COLUMN_Y4 ", " COLUMN_REGIONAME " FROM " TABLE_AUTOMATICSHOTINGCALIBRATION));


    std::vector<std::shared_ptr<AutomaticShotingCoefCalibration>> automaticshotingcoefcalibrations ;

    for (int i = 0 ; i < p.capacity() ; i++ ) {
        if (p.empty()==false)
        {
            std::shared_ptr<AutomaticShotingCoefCalibration> automaticshotingcoefcalibration = nullptr ;
            automaticshotingcoefcalibration = std::make_shared<AutomaticShotingCoefCalibration>();

            automaticshotingcoefcalibration->xOfset = p[i][0].as<int>();
            automaticshotingcoefcalibration->yOfset = p[i][1].as<int>();
            automaticshotingcoefcalibration->detectorWidth = p[i][2].as<int>();
            automaticshotingcoefcalibration->detectorHeight = p[i][3].as<int>();
            automaticshotingcoefcalibration->objectOfset = p[i][4].as<int>();
            automaticshotingcoefcalibration->x1 = p[i][5].as<int>();
            automaticshotingcoefcalibration->y1 = p[i][6].as<int>();
            automaticshotingcoefcalibration->x2 = p[i][7].as<int>();
            automaticshotingcoefcalibration->y2 = p[i][8].as<int>();
            automaticshotingcoefcalibration->x3 = p[i][9].as<int>();
            automaticshotingcoefcalibration->y3 = p[i][10].as<int>();
            automaticshotingcoefcalibration->x4 = p[i][11].as<int>();
            automaticshotingcoefcalibration->y4 = p[i][12].as<int>();
            automaticshotingcoefcalibration->regionName = p[i][13].as<std::string>();

            automaticshotingcoefcalibrations.push_back(automaticshotingcoefcalibration) ;
        }

    }
    return automaticshotingcoefcalibrations;
}

std::shared_ptr<LocationcoefCalibration> CalibrationRepository::GetLocationCoefCalibration()
{
    pqxx::nontransaction n(*conn.get());
    pqxx::result p(n.exec("SELECT " COLUMN_MINOBJECTX ", " COLUMN_MINOBJECTY ", " COLUMN_MAXOBJECTX ", " COLUMN_MAXOBJECTY ", " COLUMN_OBJECTX ", " COLUMN_OBJECTY ", " COLUMN_AX ", " COLUMN_BX ", " COLUMN_AY ", " COLUMN_BY " FROM " TABLE_LOCATIONCALIBRATION));

    std::shared_ptr<LocationcoefCalibration> locationcoefcalibration = nullptr;
    locationcoefcalibration = std::make_shared<LocationcoefCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        locationcoefcalibration->MinObjectX = p[0][0].as<int>();
        locationcoefcalibration->MinObjectY = p[0][1].as<int>();
        locationcoefcalibration->MaxObjectX = p[0][2].as<int>();
        locationcoefcalibration->MaxObjectY = p[0][3].as<int>();
        locationcoefcalibration->ObjectX = p[0][4].as<int>();
        locationcoefcalibration->ObjectY = p[0][5].as<int>();
        locationcoefcalibration->AX = p[0][6].as<int>();
        locationcoefcalibration->BX = p[0][7].as<int>();
        locationcoefcalibration->AY = p[0][8].as<int>();
        locationcoefcalibration->BY = p[0][9].as<int>();
    }
    return locationcoefcalibration;
}


std::shared_ptr<DetectorTypeCalibration> CalibrationRepository::GetDetectorTypeCalibration()
{
    pqxx::nontransaction n(*conn.get());
    pqxx::result p(n.exec("SELECT * FROM " TABLE_DETECTOR_TYPE));

    std::shared_ptr<DetectorTypeCalibration> detectortypecalibration = std::make_shared<DetectorTypeCalibration>();
    //Query result to model
    if (p.empty()==false){
            detectortypecalibration->type = p[0][0].as<std::string>();
            detectortypecalibration->binning = p[0][1].as<int>() ;
    }
    return detectortypecalibration;
}

std::shared_ptr<Plugins> CalibrationRepository::GetPlugins()
{
    pqxx::nontransaction n(*conn.get());
    pqxx::result p(n.exec("SELECT " COLUMN_PLUG  " FROM " TABLE_PLUGINS));

    std::shared_ptr<Plugins> plugins = nullptr;
    plugins = std::make_shared<Plugins>();
    //Query result to model
    if (p.empty()==false)
    {
        plugins->Plug = p[0][0].as<std::string>();
    }
    return plugins;
}

//std::shared_ptr<DebugModeCalibration> CalibrationRepository::GetDebugModeCalibration()
//{
//    pqxx::nontransaction n(*conn.get());
//    pqxx::result p(n.exec("SELECT " COLUMN_MODE  " FROM " TABLE_DEBUG_MODE));

//    std::shared_ptr<DebugModeCalibration> debugmodecalibration = nullptr;
//    debugmodecalibration = std::make_shared<DebugModeCalibration>();
//    //Query result to model
//    if (p.empty()==false)
//    {
//        debugmodecalibration->mode = p[0][0].as<bool>();
//    }
//    return debugmodecalibration;
//}

std::shared_ptr<DistortionCoefVisibleCalibration> CalibrationRepository::GetDistortionCoefVisibleCalibration(int cameratype)
{
    pqxx::nontransaction n(*conn.get());

    pqxx::result p(n.exec("SELECT " COLUMN_K1_VISIBLE ", " COLUMN_K2_VISIBLE ", " COLUMN_K3_VISIBLE ", " COLUMN_P1_VISIBLE ", " COLUMN_P2_VISIBLE ", " COLUMN_CAMERATYPE_VISIBLE " FROM " TABLE_DISTROTIONCOEFCALIBRATION_VISIBLE
                          " where " COLUMN_CAMERATYPE_VISIBLE " = " + std::to_string(cameratype)));

    std::shared_ptr<DistortionCoefVisibleCalibration> distortioncoefvisiblecalibration = nullptr;
    distortioncoefvisiblecalibration = std::make_shared<DistortionCoefVisibleCalibration>();
    //Query result to model
    if (p.empty()==false)
    {
        distortioncoefvisiblecalibration->K1 = p[0][0].as<float>();
        distortioncoefvisiblecalibration->K2 = p[0][1].as<float>();
        distortioncoefvisiblecalibration->K3 = p[0][2].as<float>();
        distortioncoefvisiblecalibration->P1 = p[0][3].as<float>();
        distortioncoefvisiblecalibration->P2 = p[0][4].as<float>();
        distortioncoefvisiblecalibration->CameraType = p[0][5].as<int>();
    }
    return distortioncoefvisiblecalibration;
}
