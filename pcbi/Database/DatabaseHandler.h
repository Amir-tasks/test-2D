#ifndef DATABASE_DATABASE_HANDLER_H
#define DATABASE_DATABASE_HANDLER_H

#include <fmt/core.h>
#include <regex>
#include <utility>
#include <QDate>
#include <QObject>
#include <QVariant>
#include <QString>

#include "Repositories/UserRepository.h"
#include "Repositories/RoleRepository.h"
#include "Repositories/CategoryRepository.h"
#include "Repositories/ProjectRepository.h"
#include "Repositories/CustomerRepository.h"
#include "Repositories/CalibrationRepository.h"
#include "config.h"

class DatabaseHandler: public QObject {
    Q_OBJECT

public:
    DatabaseHandler() ;

//    Q_INVOKABLE QVariantList testDataForExport ();
    Q_INVOKABLE QVariant getDateTimeJalali();
    Q_INVOKABLE void Log(std::string msg);

    //-----------------------Insert &  update  & Delete  for user and project and customer

    Q_INVOKABLE int insertProjectWithid (QString name, int creatorId, int CustomerId);
    Q_INVOKABLE int updateProject (QString name, int createrId,  int CustomerId, int id);
    Q_INVOKABLE int deleteProject (int id);

    Q_INVOKABLE int insertProjectProfile (bool median, bool sharpen , int average , bool inversion , bool normalize , int gain ,
                                          int exposure , int lowerHist , int uperHist , int voltage , int current , int x ,
                                          int y , int mag , int tilt , int z , int s , int dz , int sz);
    Q_INVOKABLE int updateProjectProfile (bool median, bool sharpen , int average , bool inversion , bool normalize , int gain ,
                                          int exposure , int lowerHist , int uperHist , int voltage , int current , int x ,
                                          int y , int mag , int tilt , int z , int s , int dz , int sz, int id);

    Q_INVOKABLE int insertCustomer (QString fname, QString lname, QString companyName, QString economicId, QString email,
                                     QString phone, int customerType);
    Q_INVOKABLE int updateCustomer (QString fname, QString lname, QString companyName, QString economicId, QString phone,
                                     QString emai ,int customerType , int id);
    Q_INVOKABLE int deleteCustomer (int id );
    Q_INVOKABLE int insertUser (QString fname, QString lname, QString phone, QString  username, QString password , int role);
    Q_INVOKABLE int updateUser (QString fname, QString lname, QString phone, QString username , QString password, int id, int role);
    Q_INVOKABLE int deleteUser (int id  );

    Q_INVOKABLE int insertRole (QString name, int access);
    Q_INVOKABLE int updateRole (QString name, int access, int id);
    Q_INVOKABLE int deleteRole (int id  );

    //--------------------------Customer Information  for Project CRUD

    Q_INVOKABLE QVariantList customerListWithId();
    Q_INVOKABLE QVariantList roleListWithId();
    Q_INVOKABLE QVariantList userListWithId();
    Q_INVOKABLE QVariantList projectListWithId();
    Q_INVOKABLE QVariantList labelList();
    Q_INVOKABLE QVariantList getSearchedCustomerInfo(QString Instance);


    //--------------------------Counters for pagination

    Q_INVOKABLE int customerGetPagesCount ();
    Q_INVOKABLE int projectGetPagesCount ();
    Q_INVOKABLE int userGetPagesCount ();
    Q_INVOKABLE int roleGetPagesCount ();

    //-------------------------- Calibration methods

    Q_INVOKABLE int updatePositionCalibration (int minobjx, int minobjy, int maxobjx, int maxobjy, float imagescale);
    Q_INVOKABLE QVariant getPositionCalibration ();

    Q_INVOKABLE int updateAutomationCalibration (int Obj_offset, int Det_offset, int Det_width, int Det_height, int Det_calib_width, int Det_calib_height);
    Q_INVOKABLE QVariant getAutomationCalibration ();

    Q_INVOKABLE int updateSphericalmatCalibration (float fx, float c1_r2, float cx, float c2_r1, float fy, float cy, float c3_r1, float c3_r2, float c3_r3, int cameratype);
    Q_INVOKABLE QVariant getSphericalmatCalibration (int cameratype);
    std::shared_ptr<SphericalmatCalibration> getSphericalmatCalibrationRAW(int cameratype);

    Q_INVOKABLE int updateSphericalmatVisibleCalibration (float fx, float c1_r2, float cx, float c2_r1, float fy, float cy, float c3_r1, float c3_r2, float c3_r3, int cameratype);
    Q_INVOKABLE QVariant getSphericalmatVisibleCalibration (int cameratype);
    std::shared_ptr<SphericalmatVisibleCalibration> getSphericalmatVisibleCalibrationRAW(int cameratype);

    Q_INVOKABLE void updateCropregionCalibration (int top_left_x, int top_left_y, int bottom_right_x, int bottom_right_y, int cameratype);
    Q_INVOKABLE QVariant getCropregionCalibration (int cameratype);
    std::shared_ptr<CropRegionCalibration> getCropregionCalibrationRAW(int cameratype);

    Q_INVOKABLE void updateCropregionVisibleCalibration (int top_left_x, int top_left_y, int bottom_right_x, int bottom_right_y, int cameratype);
    Q_INVOKABLE QVariant getCropregionVisibleCalibration (int cameratype);
    std::shared_ptr<CropRegionVisibleCalibration> getCropregionVisibleCalibrationRAW(int cameratype);

    Q_INVOKABLE int updatePerspectiveCalibration (int top_left_x, int top_left_y, int top_right_x, int top_right_y,int bottom_left_x, int bottom_left_y,int bottom_right_x, int bottom_right_y, int cameratype);
    Q_INVOKABLE QVariant getPerspectiveCalibration (int cameratype);
    std::shared_ptr<PerspectiveCalibration> getPerspectiveCalibrationRAW(int cameratype);

    Q_INVOKABLE void updatePerspectiveVisibleCalibration (int top_left_x, int top_left_y, int top_right_x, int top_right_y,int bottom_left_x, int bottom_left_y,int bottom_right_x, int bottom_right_y, int cameratype);
    Q_INVOKABLE QVariant getPerspectiveVisibleCalibration (int cameratype);
    std::shared_ptr<PerspectiveVisibleCalibration> getPerspectiveVisibleCalibrationRAW(int cameratype);

    Q_INVOKABLE int updateRotationflipCalibration (int rotate, bool flip_h, bool flip_v, int cameratype);
    Q_INVOKABLE QVariant getRotationflipCalibration (int cameratype);
    std::shared_ptr<RotationFlipCalibration> getRotationflipCalibrationRAW(int cameratype);

    Q_INVOKABLE int updateRotationflipVisibleCalibration (int rotate, bool flip_h, bool flip_v, int cameratype);
    Q_INVOKABLE QVariant getRotationflipVisibleCalibration (int cameratype);
    std::shared_ptr<RotationFlipVisibleCalibration> getRotationflipVisibleCalibrationRAW(int cameratype);

    Q_INVOKABLE int updateDistortioncoefCalibration (float k1, float k2, float k3, float p1,float p2,int cameratype);
    Q_INVOKABLE QVariant getDistortioncoefCalibration (int cameratype);
    std::shared_ptr<DistortionCoefCalibration> getDistortioncoefCalibrationRAW(int cameratype);

    Q_INVOKABLE void updateDistortioncoefVisibleCalibration (float k1, float k2, float k3, float p1,float p2,int cameratype);
    Q_INVOKABLE QVariant getDistortioncoefVisibleCalibration (int cameratype);
    std::shared_ptr<DistortionCoefVisibleCalibration> getDistortioncoefvisibleCalibrationRAW(int cameratype);

    Q_INVOKABLE int insertAutomaticShotingcoefCalibration (int x_ofset , int y_ofset , int detector_width , int detector_height ,
    int object_ofset,int x1,int y1,int x2,int y2,int x3,int y3,int x4,int y4 , QString region_name);
    Q_INVOKABLE QVariant getAutomaticShotingcoefCalibration ();
    Q_INVOKABLE int delelteAutomaticShotingcoefCalibration(QString region_name) ;

    Q_INVOKABLE int updateLocationcoefCalibration (int min_object_x , int min_object_y , int max_object_x , int max_object_y, int object_x , int object_y , int ax , int bx , int ay , int by);
    Q_INVOKABLE QVariant getLocationcoefCalibration ();

    Q_INVOKABLE int updateDetectorTypeCalibration (QString type , int binning);
    Q_INVOKABLE QVariant getDetectorTypeCalibration ();
    std::shared_ptr<DetectorTypeCalibration> getDetectorTypeCalibrationRAW();

    Q_INVOKABLE int updateMinlimitationsCalibration (QString pName ,int xMin ,int yMin ,int zMin ,int sMin ,int tMin ,int szMin ,int dzMin ,int volMin ,int curMin);
    Q_INVOKABLE QVariant getMinlimitationsCalibration (QString pName);

    Q_INVOKABLE int updateMaxlimitationsCalibration (QString pName , int xMax ,int yMax ,int zMax ,int sMax ,int tMax ,int szMax ,int dzMax ,int volMax ,int curMax);
    Q_INVOKABLE QVariant getMaxlimitationsCalibration (QString pName);

    Q_INVOKABLE int updateHomingCalibration (QString pName , int xHoming , int yHoming , int zHoming ,int sHoming , int tHoming , int szHoming , int dzHoming);
    Q_INVOKABLE QVariant getHomingCalibration (QString pName);

    //--------------------------- Project Image Methodes

//    Q_INVOKABLE QVariant getProjectImage ();
    Q_INVOKABLE int insertProjectImage (QString filename, int projectId, int exposure, int gamma, int volltage, int current,
                                         int orderX, int orderY, bool isEddit,QString label, int nofparts, int nofrows, int nofcols,int operatorid);
    Q_INVOKABLE int deleteProjectImage (int id);
    Q_INVOKABLE QVariantList getProjectImageByProjectID (int id);
    Q_INVOKABLE QVariantList getsearchImages (QVariantList projectIds,QVariantList userIds,QVariantList labels);

    Q_INVOKABLE QVariant getProjectImageById (int projectImageId);
    Q_INVOKABLE QVariant getProjectImageByFilename (QString filename);
    Q_INVOKABLE int updateProjectImageLabelByFilename (QString filename , QString label,int nofparts,int nofrows,int nofcols,QList<QVariant> labelgrid);

    Q_INVOKABLE QVariantList getLabelList (int image_id);

    Q_INVOKABLE QVariant getProjectProfileById (int profileId);

    //---------------------------Dashboard Methodes

    Q_INVOKABLE int getCountOfAllTakenImages ();
    Q_INVOKABLE int getCountOfCustomer ();
    Q_INVOKABLE int getCountOfProject ();
    Q_INVOKABLE QVariant lastProjectDetail ();
    Q_INVOKABLE QVariantList getCountOfLastWeekTokenImages ();
    Q_INVOKABLE QVariant  intervallastCapturedImage ();

    //----------------------------methodes to get and set project and User

    Q_INVOKABLE QVariant projectNameGetById(int id);

    //---------------------------new pagination with less Dependency

    Q_INVOKABLE QVariantList projectPagination (int pageId);
    Q_INVOKABLE QVariantList userPagination (int pageId);
    Q_INVOKABLE QVariantList rolePagination (int pageId);
    Q_INVOKABLE QVariantList customerPagination (int pageId);

    // ------------------------- Get  an object by  id

    Q_INVOKABLE QVariant projectGetById (int id);

    //---------------------------Config theme

    Q_INVOKABLE int setTheme (int themeId);
    Q_INVOKABLE int getTheme ();

    Q_INVOKABLE int setCameraUri (QString uri);
    Q_INVOKABLE QString getCameraUri ();


    //-------------------------Validations

    Q_INVOKABLE int userInsertValidation (QString fname, QString lname, QString phone, QString  username, QString password);
    Q_INVOKABLE int roleInsertValidation (QString name, int access);
    Q_INVOKABLE int customerInsertValidation (QString fname, QString lname, QString email, QString phone, QString companyName,
                                                   QString economicId, int customerType);
    Q_INVOKABLE int projectInsertValidation (QString name,int creatorId, int customerId);
    Q_INVOKABLE int userUpdateValidation (QString fname, QString lname, QString phone, QString  username, QString password, int id);
    Q_INVOKABLE int roleUpdateValidation (QString name, int access, int id);
    Q_INVOKABLE int customerUpdateValidation (QString fname, QString lname, QString email, QString phone, QString companyName,
                                                   QString economicId, int customerType, int id);
    Q_INVOKABLE int projectUpdateValidation (QString name, int creatorId, int customerId, int id);
    Q_INVOKABLE int userDeleteValidation (int id);
    Q_INVOKABLE int roleDeleteValidation (int id);
    Q_INVOKABLE int customrDeleteValidation (int id);
    Q_INVOKABLE int projectDeleteValidation (int id);
    Q_INVOKABLE int defaultUserHandler ();

    Q_INVOKABLE int getCertainProjectsImageCount (int Project_id);


    Q_INVOKABLE int databaseConnectionStatus();
    Q_INVOKABLE int databaseStructCorrect();

    //====================Login with returning new id
    Q_INVOKABLE int  getUserFromLogin (QString username , QString password);
//    Q_INVOKABLE bool checkAdminRole ();
    Q_INVOKABLE QVariant getOnlineUserAccess();

    //-------------------------Plugins
    Q_INVOKABLE int updatePlugins (QString plug);
    Q_INVOKABLE QVariant getPlugins();

private:
    ProjectImage projectImage;
    User user;
    Project project;
    std::shared_ptr<pqxx::connection> conn;
    User LoginedUser ;
    std::string connectionString="dbname = arman user = arman password = '110110110' host = armandb  port = 5432";

    std::unique_ptr<UserRepository> userRepository;
    std::unique_ptr<RoleRepository> roleRepository;
    std::unique_ptr<CategoryRepository> categoryRepository;
    std::unique_ptr<ProjectRepository> projectRepository;
    std::unique_ptr<CustomerRepository> customerRepository;
    std::unique_ptr<CalibrationRepository> calibrationRepository;

    std::string databaseStructCorrect_query="ALTER TABLE public.automatic_shoting_calibration \
                                       ADD COLUMN IF NOT EXISTS x_ofset1 integer,\
                                       ADD COLUMN IF NOT EXISTS y_ofset integer,\
                                       ADD COLUMN IF NOT EXISTS detector_width integer,\
                                       ADD COLUMN IF NOT EXISTS detector_height integer,\
                                       ADD COLUMN IF NOT EXISTS object_ofset integer,\
                                       ADD COLUMN IF NOT EXISTS x1 integer DEFAULT 540,\
                                       ADD COLUMN IF NOT EXISTS y1 integer DEFAULT 1480,\
                                       ADD COLUMN IF NOT EXISTS x2 integer DEFAULT 480,\
                                       ADD COLUMN IF NOT EXISTS y2 integer DEFAULT 1450,\
                                       ADD COLUMN IF NOT EXISTS x3 integer DEFAULT 1480,\
                                       ADD COLUMN IF NOT EXISTS y3 integer DEFAULT 540,\
                                       ADD COLUMN IF NOT EXISTS x4 integer DEFAULT 1480,\
                                       ADD COLUMN IF NOT EXISTS y4 integer DEFAULT 1480,\
                                       ADD COLUMN IF NOT EXISTS region_name character varying(255),\
                                    OWNER TO arman;\
                                    ALTER TABLE public.automatic_shoting_calibration \
                                       ALTER COLUMN x_ofset TYPE integer,\
                                       ALTER COLUMN y_ofset TYPE integer,\
                                       ALTER COLUMN detector_width TYPE integer,\
                                       ALTER COLUMN detector_height TYPE integer,\
                                       ALTER COLUMN object_ofset TYPE integer,\
                                       ALTER COLUMN x1 TYPE integer,ALTER COLUMN x1  SET DEFAULT 540,\
                                       ALTER COLUMN y1 TYPE integer,ALTER COLUMN y1  SET DEFAULT 1480,\
                                       ALTER COLUMN x2 TYPE integer,ALTER COLUMN x2  SET DEFAULT 480,\
                                       ALTER COLUMN y2 TYPE integer,ALTER COLUMN y2  SET DEFAULT 1450,\
                                       ALTER COLUMN x3 TYPE integer,ALTER COLUMN x3  SET DEFAULT 1480,\
                                       ALTER COLUMN y3 TYPE integer,ALTER COLUMN y3  SET DEFAULT 540,\
                                       ALTER COLUMN x4 TYPE integer,ALTER COLUMN x4  SET DEFAULT 1480,\
                                       ALTER COLUMN y4 TYPE integer,ALTER COLUMN y4  SET DEFAULT 1480,\
                                       ALTER COLUMN region_name TYPE character varying(255);";

};


#endif //DATABASE_DATABASE_HANDLER_H
