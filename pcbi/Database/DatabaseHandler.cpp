#include "pcbi/Database/DatabaseHandler.h"
#include <QCalendar>
#include <QDebug>
#include <syslog.h>
#include <cmath>

DatabaseHandler::DatabaseHandler() {

    try{
        conn = std::make_shared<pqxx::connection>(connectionString);

        userRepository = std::unique_ptr<UserRepository>(new UserRepository(conn));
        roleRepository = std::unique_ptr<RoleRepository>(new RoleRepository(conn));
        categoryRepository = std::unique_ptr<CategoryRepository>(new CategoryRepository(conn));
        customerRepository = std::unique_ptr<CustomerRepository>(new CustomerRepository(conn));
        projectRepository = std::unique_ptr<ProjectRepository>(new ProjectRepository(conn));
        calibrationRepository = std::unique_ptr<CalibrationRepository>(new CalibrationRepository(conn));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error connecting to database. make sure the postgress service is running");
    }
}

auto date2jalali(std::string miladi){
    QCalendar jcalendar(QCalendar::System::Jalali);
    QDate gdate = QDate::fromString(QString::fromStdString(miladi.substr(0,10)),"yyyy-MM-dd");
    QCalendar::YearMonthDay ymd = jcalendar.partsFromDate(gdate);
    auto jdate =  fmt::format("{}/{:02d}/{:02d} {}:{}:{}", ymd.year, ymd.month, ymd.day,miladi.substr(11,2),miladi.substr(14,2),miladi.substr(17,2));
    return jdate;
}

QVariant DatabaseHandler::getDateTimeJalali()
{
    QString date = QDate::currentDate().toString("yyyy-MM-dd");
    QString time = QTime::currentTime().toString();
    return QString::fromStdString(date2jalali((date+" "+time).toStdString()));
}

struct Partition{
    std::string Name;
    std::string Path;
    std::string Free;
    std::string Used;
    std::string MountPoint;
};

struct Device{
    std::string Name;
    std::string Halname;
    std::string Vendor;
    std::vector<Partition> Partitions;
};




void DatabaseHandler::Log(std::string msg)
{
    openlog("ArmanMoj-app",LOG_CONS | LOG_PID | LOG_NDELAY, LOG_LOCAL5);
    syslog(LOG_INFO,"database log: %s",msg.c_str() );
    closelog();
#if defined DEBUG_DATABASE || defined DEBUG
    std::cout << "database log: " << msg << std::endl;
#endif
}

std::string ModelToStr (std::shared_ptr<PositionCalibration> positioncalibration){
    auto object = fmt::format(
                "{{"
                "            \"min_obj_x\":{},"
                "            \"max_obj_x\":{},"
                "            \"min_obj_y\":{},"
                "            \"max_obj_y\":{},"
                "            \"image_scale\":{}"
                "             }}",
                positioncalibration->Min_obj_x,
                positioncalibration->Max_obj_x,
                positioncalibration->Min_obj_y,
                positioncalibration->Max_obj_y,
                positioncalibration->Image_scale);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<HomingCalibration> homingcalibration){
    auto object = fmt::format(
                "{{"
                "            \"pName\":\"{}\","
                "            \"xHoming\":{},"
                "            \"yHoming\":{},"
                "            \"zHoming\":{},"
                "            \"sHoming\":{},"
                "            \"tHoming\":{},"
                "            \"szHoming\":{},"
                "            \"dzHoming\":{}"
                "             }}",
                homingcalibration->pName,
                homingcalibration->xHoming,
                homingcalibration->yHoming,
                homingcalibration->zHoming,
                homingcalibration->sHoming,
                homingcalibration->tHoming,
                homingcalibration->szHoming,
                homingcalibration->dzHoming
                );

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<AutomationCalibration> automationcalibration){
    auto object = fmt::format(
                "{{"
                "            \"Obj_offset\":{},"
                "            \"Det_offset\":{},"
                "            \"Det_width\":{},"
                "            \"Det_height\":{},"
                "            \"Det_calib_width\":{},"
                "            \"Det_calib_height\":{}"
                "             }}",
                automationcalibration->Obj_offset,
                automationcalibration->Det_offset,
                automationcalibration->Det_width,
                automationcalibration->Det_height,
                automationcalibration->Det_calib_width,
                automationcalibration->Det_calib_height);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<SphericalmatCalibration> sphericalmatcalibration){
    auto object = fmt::format(
                "{{"
                "            \"Fx\":{},"
                "            \"C1R2\":{},"
                "            \"CX\":{},"
                "            \"C2R1\":{},"
                "            \"FY\":{},"
                "            \"CY\":{},"
                "            \"C3R1\":{},"
                "            \"C3R2\":{},"
                "            \"C3R3\":{},"
                "            \"CameraType\":{}"
                "             }}",
                sphericalmatcalibration->Fx,
                sphericalmatcalibration->C1R2,
                sphericalmatcalibration->Cx,
                sphericalmatcalibration->C2R1,
                sphericalmatcalibration->Fy,
                sphericalmatcalibration->Cy,
                sphericalmatcalibration->C3R1,
                sphericalmatcalibration->C3R2,
                sphericalmatcalibration->C3R3,
                sphericalmatcalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<SphericalmatVisibleCalibration> sphericalmatvisiblecalibration){
    auto object = fmt::format(
                "{{"
                "            \"Fx\":{},"
                "            \"C1R2\":{},"
                "            \"CX\":{},"
                "            \"C2R1\":{},"
                "            \"FY\":{},"
                "            \"CY\":{},"
                "            \"C3R1\":{},"
                "            \"C3R2\":{},"
                "            \"C3R3\":{},"
                "            \"CameraType\":{}"
                "             }}",
                sphericalmatvisiblecalibration->Fx,
                sphericalmatvisiblecalibration->C1R2,
                sphericalmatvisiblecalibration->Cx,
                sphericalmatvisiblecalibration->C2R1,
                sphericalmatvisiblecalibration->Fy,
                sphericalmatvisiblecalibration->Cy,
                sphericalmatvisiblecalibration->C3R1,
                sphericalmatvisiblecalibration->C3R2,
                sphericalmatvisiblecalibration->C3R3,
                sphericalmatvisiblecalibration->CameraType);

    return object.c_str ();
}



std::string ModelToStr (std::shared_ptr<CropRegionCalibration> cropregioncalibration){
    auto object = fmt::format(
                "{{"
                "            \"TopLeftX\":{},"
                "            \"TopLeftY\":{},"
                "            \"BottomRightX\":{},"
                "            \"BottomRightY\":{},"
                "            \"CameraType\":{}"
                "             }}",
                cropregioncalibration->TopLeftX,
                cropregioncalibration->TopLeftY,
                cropregioncalibration->BottomRightX,
                cropregioncalibration->BottomRightY,
                cropregioncalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<CropRegionVisibleCalibration> cropregionvisiblecalibration){
    auto object = fmt::format(
                "{{"
                "            \"TopLeftX\":{},"
                "            \"TopLeftY\":{},"
                "            \"BottomRightX\":{},"
                "            \"BottomRightY\":{},"
                "            \"CameraType\":{}"
                "             }}",
                cropregionvisiblecalibration->TopLeftX,
                cropregionvisiblecalibration->TopLeftY,
                cropregionvisiblecalibration->BottomRightX,
                cropregionvisiblecalibration->BottomRightY,
                cropregionvisiblecalibration->CameraType);

    return object.c_str ();
}



std::string ModelToStr (std::shared_ptr<PerspectiveCalibration> perspectivecalibration){
    auto object = fmt::format(
                "{{"
                "            \"TopLeftX\":{},"
                "            \"TopLeftY\":{},"
                "            \"TopRightX\":{},"
                "            \"TopRightY\":{},"
                "            \"BottomLeftX\":{},"
                "            \"BottomLeftY\":{},"
                "            \"BottomRightX\":{},"
                "            \"BottomRightY\":{},"
                "            \"CameraType\":{}"
                "             }}",
                perspectivecalibration->TopLeftX,
                perspectivecalibration->TopLeftY,
                perspectivecalibration->TopRightX,
                perspectivecalibration->TopRightY,
                perspectivecalibration->BottomLeftX,
                perspectivecalibration->BottomLeftY,
                perspectivecalibration->BottomRightX,
                perspectivecalibration->BottomRightY,
                perspectivecalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<PerspectiveVisibleCalibration> perspectivevisiblecalibration){
    auto object = fmt::format(
                "{{"
                "            \"TopLeftX\":{},"
                "            \"TopLeftY\":{},"
                "            \"TopRightX\":{},"
                "            \"TopRightY\":{},"
                "            \"BottomLeftX\":{},"
                "            \"BottomLeftY\":{},"
                "            \"BottomRightX\":{},"
                "            \"BottomRightY\":{},"
                "            \"CameraType\":{}"
                "             }}",
                perspectivevisiblecalibration->TopLeftX,
                perspectivevisiblecalibration->TopLeftY,
                perspectivevisiblecalibration->TopRightX,
                perspectivevisiblecalibration->TopRightY,
                perspectivevisiblecalibration->BottomLeftX,
                perspectivevisiblecalibration->BottomLeftY,
                perspectivevisiblecalibration->BottomRightX,
                perspectivevisiblecalibration->BottomRightY,
                perspectivevisiblecalibration->CameraType);

    return object.c_str ();
}



std::string ModelToStr (std::shared_ptr<RotationFlipCalibration> rotationflipcalibration){
    auto object = fmt::format(
                "{{"
                "            \"Rotate\":{},"
                "            \"FlipH\":{},"
                "            \"FlipV\":{},"
                "            \"CameraType\":{}"
                "             }}",
                rotationflipcalibration->Rotate,
                rotationflipcalibration->FlipH,
                rotationflipcalibration->FlipV,
                rotationflipcalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<RotationFlipVisibleCalibration> rotationflipvisiblecalibration){
    auto object = fmt::format(
                "{{"
                "            \"Rotate\":{},"
                "            \"FlipH\":{},"
                "            \"FlipV\":{},"
                "            \"CameraType\":{}"
                "             }}",
                rotationflipvisiblecalibration->Rotate,
                rotationflipvisiblecalibration->FlipH,
                rotationflipvisiblecalibration->FlipV,
                rotationflipvisiblecalibration->CameraType);

    return object.c_str ();
}



std::string ModelToStr (std::shared_ptr<ProjectImage> projectImage){
    auto object = fmt::format(
                "{{"
                "            \"id\":{},"
                "            \"voltage\":{},"
                "            \"current\":{},"
                "            \"exposure\":{},"
                "            \"gamma\":{},"
                "            \"orderx\":{},"
                "            \"ordery\":{},"
                "            \"filename\":\"{}\","
                "            \"project_id\":{},"
                "            \"is_edit\":{},"
                "            \"label\":\"{}\","
                "            \"nofparts\":{},"
                "            \"nofrows\":{},"
                "            \"nofcols\":{}"
                "             }}",
                projectImage->Id,
                projectImage->Voltage,
                projectImage->Current,
                projectImage->Exposure,
                projectImage->Gamma,
                projectImage->OrderX,
                projectImage->OrderY,
                projectImage->Filename,
                projectImage->ProjectId,
                // t or f is psql bool returning
                (projectImage->Is_edit == "t")?"true":"false",
                projectImage->Label,
                projectImage->nofparts,
                projectImage->nofrows,
                projectImage->nofcols);
    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<DistortionCoefCalibration> distortioncoefcalibration){
    auto object = fmt::format(
                "{{"
                "            \"K1\":{},"
                "            \"K2\":{},"
                "            \"K3\":{},"
                "            \"P1\":{},"
                "            \"P2\":{},"
                "            \"CameraType\":{}"
                "             }}",
                distortioncoefcalibration->K1,
                distortioncoefcalibration->K2,
                distortioncoefcalibration->K3,
                distortioncoefcalibration->P1,
                distortioncoefcalibration->P2,
                distortioncoefcalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<DistortionCoefVisibleCalibration> distortioncoefvisiblecalibration){
    auto object = fmt::format(
                "{{"
                "            \"K1\":{},"
                "            \"K2\":{},"
                "            \"K3\":{},"
                "            \"P1\":{},"
                "            \"P2\":{},"
                "            \"CameraType\":{}"
                "             }}",
                distortioncoefvisiblecalibration->K1,
                distortioncoefvisiblecalibration->K2,
                distortioncoefvisiblecalibration->K3,
                distortioncoefvisiblecalibration->P1,
                distortioncoefvisiblecalibration->P2,
                distortioncoefvisiblecalibration->CameraType);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<DetectorTypeCalibration> detectortypecalibration){
    auto object = fmt::format(
                "{{"
                "            \"type\":\"{}\","
                "            \"binning\":{}"
                "             }}",
                detectortypecalibration->type ,
                detectortypecalibration->binning);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<DebugModeCalibration> debugmodecalibration){
    auto object = fmt::format(
                "{{"
                "            \"mode\":{},"
                "             }}",
                debugmodecalibration->mode);

    return object.c_str ();
}


QStringList ModelToVecStr (std::vector<std::shared_ptr<AutomaticShotingCoefCalibration>> automaticshotingcoefcalibrations){
    QStringList model ;
    for (const auto& automaticshotingcoefcalibration : automaticshotingcoefcalibrations) {
        auto object = fmt::format(
                    "{{"
                    "            \"xOfset\":{},"
                    "            \"yOfset\":{},"
                    "            \"detectorWidth\":{},"
                    "            \"detectorHeight\":{},"
                    "            \"objectOfset\":{},"
                    "            \"x1\":{},"
                    "            \"y1\":{},"
                    "            \"x2\":{},"
                    "            \"y2\":{},"
                    "            \"x3\":{},"
                    "            \"y3\":{},"
                    "            \"x4\":{},"
                    "            \"y4\":{},"
                    "            \"regionName\":\"{}\""
                    "             }}",

                    automaticshotingcoefcalibration->xOfset,
                    automaticshotingcoefcalibration->yOfset,
                    automaticshotingcoefcalibration->detectorWidth,
                    automaticshotingcoefcalibration->detectorHeight,
                    automaticshotingcoefcalibration->objectOfset,
                    automaticshotingcoefcalibration->x1,
                    automaticshotingcoefcalibration->y1,
                    automaticshotingcoefcalibration->x2,
                    automaticshotingcoefcalibration->y2,
                    automaticshotingcoefcalibration->x3,
                    automaticshotingcoefcalibration->y3,
                    automaticshotingcoefcalibration->x4,
                    automaticshotingcoefcalibration->y4,
                    automaticshotingcoefcalibration->regionName);

        model.push_back(QString::fromStdString(object)) ;
    }
    return model ;
}


std::string ModelToStr (std::shared_ptr<LocationcoefCalibration> locationcoefcalibration){
    auto object = fmt::format(
                "{{"
                "            \"MinObjectX\":{},"
                "            \"MinObjectY\":{},"
                "            \"MaxObjectX\":{},"
                "            \"MaxObjectY\":{},"
                "            \"ObjectX\":{},"
                "            \"ObjectY\":{},"
                "            \"AX\":{},"
                "            \"BX\":{},"
                "            \"AY\":{},"
                "            \"BY\":{}"
                "             }}",
                locationcoefcalibration->MinObjectX,
                locationcoefcalibration->MinObjectY,
                locationcoefcalibration->MaxObjectX,
                locationcoefcalibration->MaxObjectY,
                locationcoefcalibration->ObjectX,
                locationcoefcalibration->ObjectY,
                locationcoefcalibration->AX,
                locationcoefcalibration->BX,
                locationcoefcalibration->AY,
                locationcoefcalibration->BY) ;

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<LabelList> labellist){
    auto object = fmt::format(
                "{{"
                "            \"Id\":{},"
                "            \"Row\":{},"
                "            \"Col\":{},"
                "            \"Serial\":\"{}\""
                "             }}",
                labellist->Id,
                labellist->Row,
                labellist->Col,
                labellist->Serial) ;

    return object.c_str ();
}


std::string ModelToStr (std::shared_ptr<Role> rolerecord){
    auto object = fmt::format(
                "{{"
                "            \"Id\":{},"
                "            \"Access\":{},"
                "            \"Name\":\"{}\""
                "             }}",
                rolerecord->Id,
                rolerecord->Access,
                rolerecord->Name);

    return object.c_str ();
}

std::string ModelToStr (std::shared_ptr<Plugins> plugin){
    auto object = fmt::format(
                "{{"
                "            \"Plug\":\"{}\""
                "             }}",
                plugin->Plug);
    return object.c_str();
}

std::string ModelToStr (std::shared_ptr<MinLimitations> minlimitations){
    auto object = fmt::format(
                "{{"
                "            \"pName\":\"{}\","
                "            \"xMin\":{},"
                "            \"yMin\":{},"
                "            \"zMin\":{},"
                "            \"sMin\":{},"
                "            \"tMin\":{},"
                "            \"szMin\":{},"
                "            \"dzMin\":{},"
                "            \"volMin\":{},"
                "            \"curMin\":{}"
                "             }}",
                minlimitations->pName,
                minlimitations->xMin,
                minlimitations->yMin,
                minlimitations->zMin,
                minlimitations->sMin,
                minlimitations->tMin,
                minlimitations->szMin,
                minlimitations->dzMin,
                minlimitations->volMin,
                minlimitations->curMin
                );
    return object.c_str();
}

std::string ModelToStr (std::shared_ptr<MaxLimitations> maxlimitations){
    auto object = fmt::format(
                "{{"
                "            \"pName\":\"{}\","
                "            \"xMax\":{},"
                "            \"yMax\":{},"
                "            \"zMax\":{},"
                "            \"sMax\":{},"
                "            \"tMax\":{},"
                "            \"szMax\":{},"
                "            \"dzMax\":{},"
                "            \"volMax\":{},"
                "            \"curMax\":{}"
                "             }}",
                maxlimitations->pName,
                maxlimitations->xMax,
                maxlimitations->yMax,
                maxlimitations->zMax,
                maxlimitations->sMax,
                maxlimitations->tMax,
                maxlimitations->szMax,
                maxlimitations->dzMax,
                maxlimitations->volMax,
                maxlimitations->curMax
                );
    return object.c_str();
}

std::string ModelToStr (std::shared_ptr<ProjectProfile> projectProfile){
    auto object = fmt::format(
                "{{"
                "            \"Id\":{},"
                "            \"Median\":{},"
                "            \"Sharpen\":{},"
                "            \"Average\":{},"
                "            \"Inversion\":{},"
                "            \"Normalize\":{},"
                "            \"Gain\":{},"
                "            \"Exposure\":{},"
                "            \"LowerHist\":{},"
                "            \"UperHist\":{},"
                "            \"Voltage\":{},"
                "            \"Current\":{},"
                "            \"X\":{},"
                "            \"Y\":{},"
                "            \"Mag\":{},"
                "            \"Tilt\":{},"
                "            \"Z\":{},"
                "            \"S\":{},"
                "            \"Dz\":{},"
                "            \"Sz\":{}"
                "             }}",
                projectProfile->Id,
                projectProfile->Median,
                projectProfile->Sharpen,
                projectProfile->Average,
                projectProfile->Inversion,
                projectProfile->Normalize,
                projectProfile->Gain,
                projectProfile->Exposure,
                projectProfile->Lower_hist,
                projectProfile->Uper_hist,
                projectProfile->Voltage,
                projectProfile->Current,
                projectProfile->X,
                projectProfile->Y,
                projectProfile->Mag,
                projectProfile->Tilt,
                projectProfile->Z,
                projectProfile->S,
                projectProfile->Dz,
                projectProfile->Sz
                );
    return object.c_str();
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<ProjectImage>> imageSptrVect) {
    QVariantList imageList;
    for(auto i = imageSptrVect.begin(); i!=imageSptrVect.end (); i++) {
        imageList.append(QString(ModelToStr(*i).c_str()));
    }
    return imageList;
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<LabelList>> labelSptrVect) {
    QVariantList labelList;
    for(auto i = labelSptrVect.begin(); i!=labelSptrVect.end (); i++) {
        labelList.append(QString(ModelToStr(*i).c_str()));
    }
    return labelList;
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<User>> userSptrVect){
    QVariantList userList;
    std::string role;
    for (auto i = userSptrVect.begin(); i != userSptrVect.end() ; ++i){
        //we Send Json format type  Qvar to QML and Make Eval to have Json Object on front
        auto user = i[0].get();
        auto object = fmt::format(
                    "{{"
                    "            \"id\":{},"
                    "            \"roleid\":\"{}\","
                    "            \"rolename\":\"{}\","
                    "            \"lastName\":\"{}\","
                    "            \"userName\":\"{}\","
                    "            \"password\":\"{}\","
                    "            \"firstName\":\"{}\""
                    "             }}",
                    user->Id,
                    user->Roleid,
                    user->RoleName,
                    user->Lname,
                    user->Username,
                    user->Password,
                    user->Fname);
        userList.append(QString::fromStdString(object.c_str()));
        //we Send Json format type  Qvar to QML and Make Eval to have Json Object on front
    }
    return userList ;
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<Role>> roleSptrVect){
    QVariantList roleList;
    std::string role;
    for (auto i = roleSptrVect.begin(); i != roleSptrVect.end() ; ++i){
        //we Send Json format type  Qvar to QML and Make Eval to have Json Object on front
        auto role = i[0].get();
        auto object = fmt::format(
                    "{{"
                    "            \"id\":{},"
                    "            \"name\":\"{}\","
                    "            \"access\":\"{}\""
                    "             }}",
                    role->Id,
                    role->Name,
                    role->Access);
        roleList.append(QString::fromStdString(object.c_str()));
        //we Send Json format type  Qvar to QML and Make Eval to have Json Object on front
    }
    return roleList ;
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<Customer>> customerSptrVect){
    QVariantList customerList;
    for (auto i = customerSptrVect.begin(); i != customerSptrVect.end() ; ++i){
        auto C = i[0].get();
        auto object = fmt::format(
                    "{{"
                    "            \"id\":{},"
                    "            \"firstName\":\"{}\","
                    "            \"lastName\":\"{}\","
                    "            \"phone\":\"{}\","
                    "            \"company\":\"{}\","
                    "            \"economicId\":\"{}\","
                    "            \"email\":\"{}\""
                    "             }}",
                    C->Id,
                    C->Fname,
                    C->Lname,
                    C->Phone,
                    C->CompanyName,
                    C->EconomicId,
                    C->Email);
        customerList.append(QString::fromStdString(object.c_str()));

        //we Send Json format type  Qvar to QML and Make Eval to have Json Object on front


    }
    return customerList;
}

QVariantList ModelToVarlist (std::vector<std::shared_ptr<ProjectView>> projectSptrVect){
    QVariantList projectList;
    for (auto i = projectSptrVect.begin(); i != projectSptrVect.end() ; ++i){
        auto project = i[0].get();
//        QCalendar calendar(QCalendar::System::Jalali);
//        std::string temp=project->Createdat;
//        QDate gdate = QDate::fromString(QString::fromStdString(temp.substr(0,10)),"yyyy-MM-dd");

//        QCalendar::YearMonthDay ymd = calendar.partsFromDate(gdate);

//        auto jdate =  fmt::format("{}{:02d}{:02d}-{}:{}:{}", ymd.year, ymd.month, ymd.day,temp.substr(11,2),temp.substr(14,2),temp.substr(17,2));
        auto jdate=date2jalali(project->Createdat);
        auto object = fmt::format(
                    "{{"
                    "            \"id\":{},"
                    "            \"name\":\"{}\","
                    "            \"creator\":\"{}\","
                    "            \"dateCreated\":\"{}\","
                    "            \"customer\":\"{}\","
                    "            \"customer_id\":{}"
                    "             }}",
                    project->Id,
                    project->Name,
                    project->CreatorName,
                    jdate,
                    project->CustomerName,
                    project->Customer_id);
        projectList.append(QString::fromStdString(object.c_str()));
    }
    return projectList;
}

User InputToModel (QString fname, QString lname, QString phone, QString  username, QString password , int role){
    User user;
    user.Fname = fname.toUtf8().constData();
    user.Lname = lname.toUtf8().constData();
    user.Phone =  phone.toUtf8().constData();
    user.Username = username.toUtf8().constData();
    user.Password = password.toUtf8().constData();
    user.Roleid = role;
    return user;
}

Role InputToModel (QString name, int access){
    Role role;
    role.Name = name.toUtf8().constData();
    role.Access = access;
    return role;
}

Customer InputToModel(QString fname, QString lname, QString companyName, QString economicId, QString email,
                      QString phone, int customerType){
    Customer customer;
    customer.Fname = fname.toUtf8().constData();
    customer.Lname = lname.toUtf8().constData();
    customer.CompanyName = companyName.toUtf8().constData();
    customer.Email = email.toUtf8().constData();
    customer.Phone = phone.toUtf8().constData();
    customer.EconomicId = economicId.toUtf8().constData();
    customer.CustomerType = customerType;
    return customer;
}

PositionCalibration InputToModel(int minobjx, int maxobjx, int minobjy, int maxobjy, float imagescale){
    PositionCalibration positioncalibration ;
    positioncalibration.Min_obj_x =  minobjx;
    positioncalibration.Max_obj_x = maxobjx;
    positioncalibration.Min_obj_y = minobjy;
    positioncalibration.Max_obj_y = maxobjy;
    positioncalibration.Image_scale = imagescale;

    return positioncalibration;
}


AutomationCalibration InputToModel(int Obj_offset, int Det_offset, int Det_width, int Det_height, int Det_calib_width, int Det_calib_height){
    AutomationCalibration automationcalibration ;
    automationcalibration.Obj_offset =  Obj_offset;
    automationcalibration.Det_offset = Det_offset;
    automationcalibration.Det_width = Det_width;
    automationcalibration.Det_height = Det_height;
    automationcalibration.Det_calib_width = Det_calib_width;
    automationcalibration.Det_calib_height = Det_calib_height;

    return automationcalibration;
}

SphericalmatCalibration InputToModel(float Fx, float C1R2, float Cx, float C2R1, float Fy, float Cy, float C3R1, float C3R2, float C3R3, int CameraType){
    SphericalmatCalibration sphericalmatcalibration ;
    sphericalmatcalibration.Fx =  Fx;
    sphericalmatcalibration.C1R2 = C1R2;
    sphericalmatcalibration.Cx = Cx;
    sphericalmatcalibration.C2R1 = C2R1;
    sphericalmatcalibration.Fy = Fy;
    sphericalmatcalibration.Cy = Cy;
    sphericalmatcalibration.C3R1 = C3R1;
    sphericalmatcalibration.C3R2 = C3R2;
    sphericalmatcalibration.C3R3 = C3R3;
    sphericalmatcalibration.CameraType = CameraType;

    return sphericalmatcalibration;
}

SphericalmatVisibleCalibration InputToModelVisible(float Fx, float C1R2, float Cx, float C2R1, float Fy, float Cy, float C3R1, float C3R2, float C3R3, int CameraType){
    SphericalmatVisibleCalibration sphericalmatvisiblecalibration ;
    sphericalmatvisiblecalibration.Fx =  Fx;
    sphericalmatvisiblecalibration.C1R2 = C1R2;
    sphericalmatvisiblecalibration.Cx = Cx;
    sphericalmatvisiblecalibration.C2R1 = C2R1;
    sphericalmatvisiblecalibration.Fy = Fy;
    sphericalmatvisiblecalibration.Cy = Cy;
    sphericalmatvisiblecalibration.C3R1 = C3R1;
    sphericalmatvisiblecalibration.C3R2 = C3R2;
    sphericalmatvisiblecalibration.C3R3 = C3R3;
    sphericalmatvisiblecalibration.CameraType = CameraType;

    return sphericalmatvisiblecalibration;
}



CropRegionCalibration InputToModel_crop(int TopLeftX, int TopLeftY, int BottomRightX, int BottomRightY, int CameraType){
    CropRegionCalibration cropregioncalibration ;
    cropregioncalibration.TopLeftX =  TopLeftX;
    cropregioncalibration.TopLeftY = TopLeftY;
    cropregioncalibration.BottomRightX = BottomRightX;
    cropregioncalibration.BottomRightY = BottomRightY;
    cropregioncalibration.CameraType = CameraType;

    return cropregioncalibration;
}

CropRegionVisibleCalibration InputToModel_cropVisible(int TopLeftX, int TopLeftY, int BottomRightX, int BottomRightY, int CameraType){
    CropRegionVisibleCalibration cropregionvisiblecalibration ;
    cropregionvisiblecalibration.TopLeftX =  TopLeftX;
    cropregionvisiblecalibration.TopLeftY = TopLeftY;
    cropregionvisiblecalibration.BottomRightX = BottomRightX;
    cropregionvisiblecalibration.BottomRightY = BottomRightY;
    cropregionvisiblecalibration.CameraType = CameraType;

    return cropregionvisiblecalibration;
}



PerspectiveCalibration InputToModel(int TopLeftX, int TopLeftY, int TopRightX, int TopRightY,int BottomLeftX, int BottomLeftY,int BottomRightX, int BottomRightY, int CameraType){
    PerspectiveCalibration perspectivecalibration ;
    perspectivecalibration.TopLeftX =  TopLeftX;
    perspectivecalibration.TopLeftY = TopLeftY;
    perspectivecalibration.TopRightX =  TopRightX;
    perspectivecalibration.TopRightY = TopRightY;
    perspectivecalibration.BottomLeftX =  BottomLeftX;
    perspectivecalibration.BottomLeftY = BottomLeftY;
    perspectivecalibration.BottomRightX = BottomRightX;
    perspectivecalibration.BottomRightY = BottomRightY;
    perspectivecalibration.CameraType = CameraType;

    return perspectivecalibration;
}

PerspectiveVisibleCalibration InputToModeVisible(int TopLeftX, int TopLeftY, int TopRightX, int TopRightY,int BottomLeftX, int BottomLeftY,int BottomRightX, int BottomRightY, int CameraType){
    PerspectiveVisibleCalibration perspectivevisiblecalibration ;
    perspectivevisiblecalibration.TopLeftX =  TopLeftX;
    perspectivevisiblecalibration.TopLeftY = TopLeftY;
    perspectivevisiblecalibration.TopRightX =  TopRightX;
    perspectivevisiblecalibration.TopRightY = TopRightY;
    perspectivevisiblecalibration.BottomLeftX =  BottomLeftX;
    perspectivevisiblecalibration.BottomLeftY = BottomLeftY;
    perspectivevisiblecalibration.BottomRightX = BottomRightX;
    perspectivevisiblecalibration.BottomRightY = BottomRightY;
    perspectivevisiblecalibration.CameraType = CameraType;

    return perspectivevisiblecalibration;
}


RotationFlipCalibration InputToModel(int Rotate, bool FlipH, bool FlipV, int CameraType){
    RotationFlipCalibration rotationflipcalibration ;
    rotationflipcalibration.Rotate =  Rotate;
    rotationflipcalibration.FlipH = FlipH;
    rotationflipcalibration.FlipV =  FlipV;
    rotationflipcalibration.CameraType = CameraType;

    return rotationflipcalibration;
}

RotationFlipVisibleCalibration InputToModelVisible(int Rotate, bool FlipH, bool FlipV, int CameraType){
    RotationFlipVisibleCalibration rotationflipvisiblecalibration ;
    rotationflipvisiblecalibration.Rotate =  Rotate;
    rotationflipvisiblecalibration.FlipH = FlipH;
    rotationflipvisiblecalibration.FlipV =  FlipV;
    rotationflipvisiblecalibration.CameraType = CameraType;

    return rotationflipvisiblecalibration;
}


DistortionCoefCalibration InputToModel(float k1, float k2, float k3, float p1, float p2, int CameraType){
    DistortionCoefCalibration distortioncoefcalibration ;
    distortioncoefcalibration.K1 =  k1;
    distortioncoefcalibration.K2 = k2;
    distortioncoefcalibration.K3 = k3;
    distortioncoefcalibration.P1 = p1;
    distortioncoefcalibration.P2 = p2;
    distortioncoefcalibration.CameraType = CameraType;

    return distortioncoefcalibration;
}

DistortionCoefVisibleCalibration InputToModelVisible(float k1, float k2, float k3, float p1, float p2, int CameraType){
    DistortionCoefVisibleCalibration distortioncoefvisiblecalibration ;
    distortioncoefvisiblecalibration.K1 =  k1;
    distortioncoefvisiblecalibration.K2 = k2;
    distortioncoefvisiblecalibration.K3 = k3;
    distortioncoefvisiblecalibration.P1 = p1;
    distortioncoefvisiblecalibration.P2 = p2;
    distortioncoefvisiblecalibration.CameraType = CameraType;

    return distortioncoefvisiblecalibration;
}


Project InputToModel(QString name, int creatorId, int CustomerId){
    Project project ;
    project.Name =  name.toUtf8().constData();
    project.Creator_id = creatorId;
    project.Customer_id = CustomerId;
    return project;
}

ProjectImage InputToModel (QString filename, int projectId, int exposure,  int gamma, int volltage, int current, int orderX, int orderY , bool isEddit
                           ,QString label, int nofparts, int nofrows,  int nofcols,int operatorid){
    ProjectImage projectImage;
    projectImage.Filename= filename.toUtf8().constData();
    projectImage.ProjectId = projectId;
    projectImage.Current = current;
    projectImage.Exposure = exposure;
    projectImage.Gamma = gamma;
    projectImage.OrderX = orderX;
    projectImage.OrderY = orderY;
    projectImage.Voltage =  volltage ;
    projectImage.Label =  label.toUtf8().constData();
    projectImage.nofparts =  nofparts ;
    projectImage.nofrows =  nofrows ;
    projectImage.nofcols =  nofcols ;
    projectImage.operatorid =  operatorid ;
    return projectImage;
}

HomingCalibration InputToModel(QString pName , int xHoming , int yHoming , int zHoming ,int sHoming , int tHoming , int szHoming , int dzHoming){
    HomingCalibration homingcalibration ;
    homingcalibration.pName = pName.toStdString();
    homingcalibration.xHoming =  xHoming;
    homingcalibration.yHoming = yHoming;
    homingcalibration.zHoming = zHoming;
    homingcalibration.sHoming = sHoming;
    homingcalibration.tHoming = tHoming;
    homingcalibration.szHoming = szHoming;
    homingcalibration.dzHoming = dzHoming;

    return homingcalibration;
}

ProjectProfile InputToModel(bool median, bool sharpen, int average, bool inversion, bool normalize, int gain,
                               int exposure, int lowerHist, int uperHist, int voltage, int current, int x, int y,
                               int mag, int tilt, int z, int s, int dz, int sz){
    ProjectProfile projectProfile ;
    projectProfile.Median = median;
    projectProfile.Sharpen =  sharpen;
    projectProfile.Average = average;
    projectProfile.Inversion = inversion;
    projectProfile.Normalize = normalize;
    projectProfile.Gain = gain;
    projectProfile.Exposure = exposure;
    projectProfile.Lower_hist = lowerHist;
    projectProfile.Uper_hist = uperHist;
    projectProfile.Voltage =  voltage;
    projectProfile.Current = current;
    projectProfile.X = x;
    projectProfile.Y = y;
    projectProfile.Mag = mag;
    projectProfile.Tilt = tilt;
    projectProfile.Z = z;
    projectProfile.S = s;
    projectProfile.Dz = dz;
    projectProfile.Sz = sz;

    return projectProfile;
}

MinLimitations InputToModelMinLimitations(QString pName , int xMin, int yMin, int zMin, int sMin, int tMin, int szMin, int dzMin, int volMin, int curMin){
    MinLimitations minlimitations ;
    minlimitations.pName = pName.toStdString();
    minlimitations.xMin = xMin;
    minlimitations.yMin = yMin;
    minlimitations.zMin = zMin;
    minlimitations.sMin = sMin;
    minlimitations.tMin = tMin;
    minlimitations.szMin = szMin;
    minlimitations.dzMin = dzMin;
    minlimitations.volMin = volMin;
    minlimitations.curMin = curMin;

    return minlimitations;
}


MaxLimitations InputToModelMaxLimitations(QString pName , int xMax, int yMax, int zMax, int sMax, int tMax, int szMax, int dzMax, int volMax, int curMax){
    MaxLimitations maxlimitations ;
    maxlimitations.pName = pName.toStdString();
    maxlimitations.xMax = xMax;
    maxlimitations.yMax = yMax;
    maxlimitations.zMax = zMax;
    maxlimitations.sMax = sMax;
    maxlimitations.tMax = tMax;
    maxlimitations.szMax = szMax;
    maxlimitations.dzMax = dzMax;
    maxlimitations.volMax = volMax;
    maxlimitations.curMax = curMax;

    return maxlimitations;
}


int CountOfPage (int recordsCount){
    return ceil(float(recordsCount)/10);
}

// delete /mthodes
int DatabaseHandler::deleteCustomer (int id){
    if(!conn) return -1;

    try{
        int errorcode=customrDeleteValidation(id);
        if(errorcode) return -2;
        customerRepository->DeleteById (id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::deleteCustomer ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::deleteProject (int id){
    if(!conn) return -1;
    try{
        int errorcode=projectDeleteValidation(id);
        if(errorcode) return -2;
        projectRepository->DeleteById (id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::deleteProject ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::insertProjectProfile(bool median, bool sharpen, int average, bool inversion, bool normalize, int gain,
                                          int exposure, int lowerHist, int uperHist, int voltage, int current, int x, int y,
                                          int mag, int tilt, int z, int s, int dz, int sz)
{
    if(!conn) return -1;
    try{
        return projectRepository->InsertProjectProfile(InputToModel (median, sharpen, average, inversion, normalize, gain, exposure, lowerHist, uperHist, voltage, current, x, y, mag, tilt, z, s, dz, sz));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertProjectProfile ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::updateProjectProfile(bool median, bool sharpen, int average, bool inversion, bool normalize, int gain,
                                          int exposure, int lowerHist, int uperHist, int voltage, int current, int x, int y,
                                          int mag, int tilt, int z, int s, int dz, int sz, int id)
{
    if(!conn) return -1;
    try{
        projectRepository->UpdateProjectProfileById(id , InputToModel (median, sharpen, average, inversion, normalize, gain, exposure, lowerHist, uperHist, voltage, current, x, y, mag, tilt, z, s, dz, sz));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateProjectProfile ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::deleteUser (int id){
    if(!conn) return -1;
    try{
        int errorcode=userDeleteValidation(id);
        if(errorcode==-2) return -3;
        else if(errorcode==-1) return -2;
        userRepository->DeleteById (id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::deleteUser ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}


int DatabaseHandler::deleteRole (int id){
    if(!conn) return -1;
    try{
        int errorcode=roleDeleteValidation(id);
        if(errorcode==-2) return -3;
        else if(errorcode==-1) return -2;
        roleRepository->DeleteById (id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::deleteRole ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

// insert and update methodes
int DatabaseHandler::insertCustomer (QString fname, QString lname, QString companyName, QString economicId, QString email,
                                     QString phone, int customerType) {
    if(!conn) return -1;
    try{
        int errorcode;
        if(customerType==1)
            errorcode=customerInsertValidation(fname , lname , "" , phone , "−−−", "---" , customerType);
        else
            errorcode=customerInsertValidation("" , "" , "" , phone , companyName , economicId , customerType);
        if(errorcode) return -2;
        customerRepository->Insert (InputToModel (fname, lname, companyName, economicId, email, phone ,customerType));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertCustomer ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::insertUser (QString fname, QString lname, QString phone, QString username, QString password , int role){
    if(!conn) return -1;
    try{
        int errorcode=userInsertValidation(fname , lname ,"-" , username,  password );
        if(errorcode) return -2;
        userRepository->Insert (InputToModel (fname, lname, phone, username, password , role));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertUser ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::insertRole (QString name, int access){
    if(!conn) return -1;
    try{
        int errorcode=roleInsertValidation(name , access);
        if(errorcode) return -2;
        roleRepository->Insert (InputToModel (name, access));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertRole ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::insertProjectWithid (QString name, int creatorId, int customerId) {
    if(!conn) return -1;
    try{
        int errorcode=projectInsertValidation(name , creatorId , customerId);
        if(errorcode) return -2;
        return projectRepository->InsertWhithReturningId (InputToModel (name, creatorId, customerId));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertProjectWithid ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::updateCustomer (QString fname, QString lname, QString companyName, QString economicId, QString phone,
                                     QString email, int customerType, int id) {
    if(!conn) return -1;
    try{
        int errorcode;
        if(customerType==1)
            errorcode=customerUpdateValidation(fname , lname , "" , phone , "---" , "---" ,1,id);
        else
            errorcode=customerUpdateValidation("−−−" , "−−−" , "" , phone, companyName , economicId , 2,id);
        if(errorcode) return -2;
        customerRepository->UpdateById (id , InputToModel (fname, lname, companyName, economicId, email, phone, customerType));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateCustomer ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::updateProject (QString name, int creatorId, int customerId, int id) {
    if(!conn) return -1;
    try{
        int errorcode=projectUpdateValidation(name , creatorId , customerId,id);
        if(errorcode) return -2;
        projectRepository->UpdateById (id, InputToModel (name, creatorId, customerId));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateProject ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int  DatabaseHandler::updateUser (QString fname, QString lname, QString phone, QString username, QString password, int id, int role){
    if(!conn) return -1;
    try{
        int errorcode=userUpdateValidation(fname , lname , phone,username,password,id);
        if(errorcode) return -2;
        userRepository->UpdateById (id, InputToModel (fname, lname, phone, username, password , role));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateUser ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int  DatabaseHandler::updateRole (QString name, int access, int id){
    if(!conn) return -1;
    try{
        int errorcode=roleUpdateValidation(name , access,id);
        if(errorcode) return -2;
        roleRepository->UpdateById (id, InputToModel (name, access));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateRole ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariant DatabaseHandler::projectNameGetById(int id){
    if(!conn) return -1;
    try{
        auto p = projectRepository->GetById (id);
        return p->Name.c_str();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::projectNameGetById ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

// this methode for insert or eddit project that get list of cusomers details

QVariantList DatabaseHandler::customerListWithId () {
    QVariantList customerListWithId;
    if(!conn) {
        customerListWithId.append(-1);
        return customerListWithId;
    }
    try{
        auto customerList = customerRepository->List ();
        for (auto i = customerList.begin(); i!= customerList.end(); ++i) {
            auto C = i[0].get();
            (C->CustomerType==1)?
                        (customerListWithId.append(QString::fromStdString(std::to_string(C->Id)+";"+C->Fname+ " " +C->Lname))):
                        (customerListWithId.append(QString::fromStdString(std::to_string(C->Id)+";"+C->CompanyName)));
        }
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::customerListWithId ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        customerListWithId.clear();
        customerListWithId.append(-1);
    }
    return customerListWithId;
}

QVariantList DatabaseHandler::userListWithId () {
    QVariantList userListWithId;
    try{
        auto userList = userRepository->List ();
        for (auto i = userList.begin(); i!= userList.end(); ++i) {
            auto U = i[0].get();
            userListWithId.append(QString::fromStdString(std::to_string(U->Id)+";"+U->Username));
        }
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::userListWithId ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        userListWithId.clear();
        userListWithId.append(-1);
    }
    return userListWithId;
}

QVariantList DatabaseHandler::projectListWithId () {
    QVariantList projectListWithId;
    try{
        auto userList = projectRepository->List ();
        for (auto i = userList.begin(); i!= userList.end(); ++i) {
            auto P = i[0].get();
            projectListWithId.append(QString::fromStdString(std::to_string(P->Id)+";"+P->Name));
        }
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::projectListWithId ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        projectListWithId.clear();
        projectListWithId.append(-1);
    }
    return projectListWithId;
}

QVariantList DatabaseHandler::labelList () {
    QVariantList alllabels;
    try{
        auto labels = projectRepository->AllLabelList ();
        for (auto i = labels.begin(); i!= labels.end(); ++i) {
            alllabels.append(QString::fromStdString(i[0]));
        }
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::labelList ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        alllabels.clear();
        alllabels.append(-1);
    }
    return alllabels;
}

QVariantList DatabaseHandler::roleListWithId () {
    QVariantList roleListWithId;
    if(!conn) {
        roleListWithId.append(-1);
        return roleListWithId;
    }
    try{
        auto roleList = roleRepository->List ();
        for (auto i = roleList.begin(); i!= roleList.end(); ++i) {
            auto R = i[0].get();
            roleListWithId.append(QString::fromStdString(std::to_string(R->Id)+";"+R->Name));
        }
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::roleListWithId ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        roleListWithId.clear();
        roleListWithId.append(-1);
    }
    return roleListWithId;
}


// this method return number of pages depend on number  of recordes for pagination
int DatabaseHandler::customerGetPagesCount() {
    return CountOfPage(getCountOfCustomer());
}

int DatabaseHandler::userGetPagesCount() {
    if(!conn) return -1;
    try{
        return CountOfPage (userRepository->RetunRecordCount());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::userGetPagesCount ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::roleGetPagesCount() {
    if(!conn) return -1;
    try{
        return CountOfPage (roleRepository->RetunRecordCount());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::roleGetPagesCount ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::projectGetPagesCount() {
    return CountOfPage (getCountOfProject());
}
// crud methodes for project Image
int DatabaseHandler::insertProjectImage  (QString filename, int projectId, int exposure,  int gamma, int volltage, int current, int orderX,
                                          int orderY , bool isEddit,QString label, int nofparts, int nofrows, int nofcols,int operatorid){
    if(!conn) return -1;
    try{
        auto projectImage = InputToModel (filename, projectId, exposure,  gamma, volltage, current, orderX, orderY, isEddit,label,nofparts,nofrows,nofcols,operatorid);
        projectImage.Is_edit = isEddit ? (projectImage.Is_edit ="t"):(projectImage.Is_edit = "f");
        projectRepository->InsertImage (projectImage);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertProjectImage ");
        std::cout<<operatorid<<std::endl;
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariantList DatabaseHandler::getLabelList (int image_id){
    QVariantList labellist;
    if(!conn){
        labellist.append(-1);
        return labellist;
    }
    try{
        return ModelToVarlist(projectRepository->GetLabelList (image_id));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getLabelList ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        labellist.clear();
        labellist.append(-1);
        return labellist;
    }
}

QVariant DatabaseHandler::getProjectProfileById(int profileId)
{
    if(!conn) return -1;
    try{
        return QString(ModelToStr(projectRepository->GetProjectProfileById(profileId)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getProjectProfileById");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

//int DatabaseHandler::insertLabelList (int count,LabelList labellist[]){
//    try{
//        projectRepository->InsertLabelList (count,labellist);
//    }
//    catch (const pqxx::pqxx_exception &e){
//        Log("Error : in method DatabaseHandler::InsertLabelList ");
//        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
//        if (s) Log(s->what());
//        return -1;
//    }
//    return 0;
//}

int DatabaseHandler::deleteProjectImage (int id) {
    if(!conn) return -1;
    try{
        projectRepository->DeleteImageById (id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::deleteProjectImage ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariant DatabaseHandler::getProjectImageById (int projectImageId) {
    if(!conn) return -1;
    try{
        return QString(ModelToStr(projectRepository->GetImageById(projectImageId)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getProjectImageById ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getProjectImageByFilename (QString filename) {
    if(!conn) return -1;
    try{
        return QString(ModelToStr (projectRepository->GetImageByFilename(filename.toStdString())).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getProjectImageByFilename ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    catch (...){
        Log("Error : in method DatabaseHandler::getProjectImageByFilename ");
        return -1;
    }
}

int DatabaseHandler::updateProjectImageLabelByFilename(QString filename, QString label,int nofparts,int nofrows,int nofcols,QList<QVariant> labelgrid)
{
    if(!conn) return -1;
    try{
        auto projectImage = projectRepository -> GetImageByFilename(filename.toStdString());
        projectImage->Label = label.toStdString();
        projectImage->nofparts = nofparts;
        projectImage->nofrows = nofrows;
        projectImage->nofcols = nofcols;
        projectRepository -> UpdateImageById(projectImage->Id,*projectImage);
        int n=labelgrid.size()/3;
        LabelList image_label_grid[n] ;
        for(int i=0;i<n;i++){
            image_label_grid[i].Id = projectImage->Id;
            image_label_grid[i].Row = labelgrid.at(3*i).toInt();
            image_label_grid[i].Col = labelgrid.at(3*i+1).toInt();
            image_label_grid[i].Serial = labelgrid.at(3*i+2).toString().toStdString();
        }
        projectRepository -> UpdateLabelList(projectImage->Id,n,image_label_grid);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateProjectImageLabelByFilename ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariantList DatabaseHandler::getProjectImageByProjectID (int id) {
    QVariantList projectImages;
    if(!conn){
        projectImages.append(-1);
        return projectImages;
    }
    try{
        return ModelToVarlist (projectRepository->GetProjectImages (id));
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getProjectImageByProjectID ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        projectImages.append(-1);
        return projectImages;
    }
}

QVariantList DatabaseHandler::getsearchImages (QVariantList projectIds,QVariantList userIds,QVariantList labels) {
    try{
        QString projectIdstr=projectIds[0].toString();
        if(projectIds[1].toString().length()) projectIdstr+=","+projectIds[1].toString();
        if(projectIds[2].toString().length()) projectIdstr+=","+projectIds[2].toString();

        QString userIdstr=userIds[0].toString();
        if(userIds[1].toString().length()) userIdstr+=","+userIds[1].toString();
        if(userIds[2].toString().length()) userIdstr+=","+userIds[2].toString();

        QString labelstr=labels[0].toString().length()?"'"+labels[0].toString()+"'":"";
        if(labels[1].toString().length()) labelstr+=",'"+labels[1].toString()+"'";
        if(labels[2].toString().length()) labelstr+=",'"+labels[2].toString()+"'";
        Log(" *** : "+labelstr.toStdString());
        return ModelToVarlist (projectRepository->getsearchImages (projectIdstr.toStdString(), userIdstr.toStdString(), labelstr.toStdString()));
    }
    catch (const pqxx::pqxx_exception &e){
        QVariantList projectImages;
        Log("Error : in method DatabaseHandler::getsearchImages ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        projectImages.append(-1);
        return projectImages;
    }
}

// get count of each table record
int DatabaseHandler::getCountOfAllTakenImages(){
    if(!conn) return -1;
    try{
        return projectRepository->GetImageCount();
    }
    catch (const pqxx::pqxx_exception &e){
        QVariantList projectImages;
        Log("Error : in method DatabaseHandler::getCountOfAllTakenImages ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        projectImages.append(-1);
        return -1;
    }
}

int DatabaseHandler::getCountOfCustomer () {    
    if(!conn) return -1;
    try{
        return  customerRepository->RetunRecordCount ();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCountOfCustomer ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::getCountOfProject () {
    if(!conn) return -1;
    try{
        return projectRepository->GetRecordCount ();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCountOfProject ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

// This mehod get Detail of last project  fro showing on Dashbour page
QVariant DatabaseHandler::lastProjectDetail () {
    if(!conn) return -1;
    try{
        auto lpd = projectRepository->GetLastProjectDetail ();
        return QString::fromStdString(std::to_string(lpd->Id)+";"+lpd->Name+";"+std::to_string(lpd->CountAll)
                                      +";"+std::to_string(lpd->CountEdit)) ;
    }
    catch (const pqxx::pqxx_exception &e){
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        Log("Error : in method DatabaseHandler::lastProjectDetail ");
        if (s) Log(s->what());
        return -1;//QString::fromStdString("0-NULL-0-0");
    }
}

// this Methodes used for Pagination
QVariantList DatabaseHandler::userPagination (int pageId) {
    QVariantList result;
    if(!conn){
        result.append(-1);
        return result;
    }
    try{
        return ModelToVarlist (userRepository->GetPage (pageId));
    }
    catch (const pqxx::pqxx_exception &e){
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        Log("Error : in method DatabaseHandler::userPagination ");
        if (s) Log(s->what());
        result.append(-1);
        return result;
    }
}

// this Methodes used for Pagination
QVariantList DatabaseHandler::rolePagination (int pageId) {
    QVariantList result;
    if(!conn){
        result.append(-1);
        return result;
    }
    try{
        return ModelToVarlist (roleRepository->GetPage (pageId));
    }
    catch (const pqxx::pqxx_exception &e){
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        Log("Error : in method DatabaseHandler::rolePagination ");
        if (s) Log(s->what());
        result.append(-1);
        return result;
    }
}

QVariantList DatabaseHandler::customerPagination (int pageId) {
    QVariantList result;
    if(!conn){
        result.append(-1);
        return result;
    }
    try{
        return ModelToVarlist (customerRepository->GetPage (pageId));
    }
    catch (const pqxx::pqxx_exception &e){
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        Log("Error : in method DatabaseHandler::customerPagination ");
        if (s) Log(s->what());
        result.append(-1);
        return result;
    }
}

QVariantList DatabaseHandler::projectPagination (int pageId) {
    QVariantList result;
    if(!conn){
        result.append(-1);
        return result;
    }
    try{
        return ModelToVarlist (projectRepository->GetPage (pageId));
    }
    catch (const pqxx::pqxx_exception &e){
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        Log("Error : in method DatabaseHandler::projectPagination ");
        if (s) Log(s->what());
        result.append(-1);
        return result;
    }
}

//this Methode fill Dashboards page Chart
int NowaDow () {
    // QDate genrate 7 for Dow of sunday and psql generate 0
    return (QDate::currentDate().dayOfWeek()==7)?(0):(QDate::currentDate().dayOfWeek());
}

QVariantList DatabaseHandler::getCountOfLastWeekTokenImages () {
    QVariantList  lastWeekTokenImages; // this var list filled by weak array an depend of Numeric daay Of week C++
    if(!conn){
        lastWeekTokenImages.append(-1);
        return lastWeekTokenImages;
    }
    try{
        int weak[7] = {0,0,0,0,0,0,0}; // this array fill by Query output
        int dow = NowaDow();
        auto week = projectRepository->GetCountOfLastWeekTakenImages();
        if (week.empty()==false){
            for (auto i = week.begin(); i != week.end() ; ++i) {
                auto da = i[0].get();
                weak[da->Dow]= da->Count;
            }
        }
        int count = 0 ;
        // this loop fill var list till now to sunday
        for (int i = dow; i >=0; i--){
            lastWeekTokenImages.append(QString::fromStdString( ""+std::to_string(i)+"-"+std::to_string(weak[i])+"" ));
            count ++;
        }
        if (count < 7){
            // fill remaining day from last seven days
            for (int i = 6; i > dow; i--){
                count ++;
                lastWeekTokenImages.append(QString::fromStdString(""+std::to_string(i)+"-"+std::to_string(weak[i])+"" ));
            }
        }
        return  lastWeekTokenImages;// the resulte retrn sorted last 7 days images count
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCountOfLastWeekTokenImages ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        lastWeekTokenImages.clear();
        lastWeekTokenImages.append(-1);//.append(QString::fromStdString( ""+std::to_string(i)+"-"+std::to_string(weak[i])+"" ));
        return lastWeekTokenImages;// the resulte retrn sorted last 7 days images count
    }

}

QVariant DatabaseHandler::projectGetById(int id){
    if(!conn) return -1;
    try{
        auto p = projectRepository->GetById (id);
//        QCalendar calendar(QCalendar::System::Jalali);
//        std::string temp=p->CreatedAt;
//        QDate gdate = QDate::fromString(QString::fromStdString(temp.substr(0,10)),"yyyy-MM-dd");

//        QCalendar::YearMonthDay ymd = calendar.partsFromDate(gdate);

//        auto jdate =  fmt::format("{}{:02d}{:02d}-{}:{}:{}", ymd.year, ymd.month, ymd.day,temp.substr(11,2),temp.substr(14,2),temp.substr(17,2));
        auto jdate=date2jalali(p->CreatedAt);

        return QString::fromStdString(std::to_string (p->Id)+";"+p->Name+";"+std::to_string (p->Customer_id)+";"+jdate);

    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::projectGetById ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

// This Method get Interval between last Cpatured Image and now
QVariant DatabaseHandler::intervallastCapturedImage(){
    if(!conn) return -1;
    try{
        std::string str="N-N-N";
        auto hm = projectRepository->GetLastWorkingTime ();
        if(hm->HasProject == true){
            str = ""+std::to_string (hm->Day) +"-"+ std::to_string (hm->Hour) +"-"+ std::to_string (hm->Minute) +"" ;
        }
        //    std::cout<<"Time----------------------------------: "<< str<<std::endl;
        return QString::fromStdString(str);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::intervallastCapturedImage ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
int DatabaseHandler::setTheme(int theme){
    if(!conn) return -1;
    try{
        categoryRepository->setTheme(theme);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::setTheme ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::getTheme () {
    if(!conn) return -1;
    try{
        return  categoryRepository->getTheme ();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getTheme ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::setCameraUri (QString uri)
{
    if(!conn) return -1;
    try{
        categoryRepository->setCameraUri(uri.toStdString());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::setCameraUri ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QString DatabaseHandler::getCameraUri (){
    if(!conn) return nullptr;
    try{
        return QString::fromStdString(categoryRepository->getCameraUri());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCameraUri ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

// fill property to ease useablility  for fron-end
//void DatabaseHandler::setProjectImage (QString filename, int projectId, int exposure, int gamma, int volltage, int current, int orderX, int orderY, bool isEddit,QString label) {
//    projectImage = InputToModel(filename, projectId, exposure, gamma, volltage, current, orderX, orderY, isEddit,label);
//    projectImage.Is_edit = isEddit?(projectImage.Is_edit ="t"):(projectImage.Is_edit ="f");
//}
// get property values
//QVariant DatabaseHandler::getProjectImage(){
//    auto object = fmt::format(
//                "{{"
//                "            \"id\":{},"
//                "            \"voltage\":{},"
//                "            \"current\":{},"
//                "            \"exposure\":{},"
//                "            \"gamma\":{},"
//                "            \"orderx\":{},"
//                "            \"ordery\":{},"
//                "            \"filename\":\"{}\","
//                "            \"project_id\":{},"
//                "            \"is_edit\":{},"
//                "            \"label\":\"{}\""
//                "             }}",
//                projectImage.Id,
//                projectImage.Voltage,
//                projectImage.Current,
//                projectImage.Exposure,
//                projectImage.Gamma,
//                projectImage.OrderX,
//                projectImage.OrderY,
//                projectImage.Filename,
//                projectImage.ProjectId,
//                (projectImage.Is_edit == "t")?"true":"false",
//                projectImage.Label);
//    return QString(object.c_str()) ;
//}


QVariant DatabaseHandler::getPositionCalibration(){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetPositionCalibration()).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getPositionCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
int DatabaseHandler::updatePositionCalibration(int minobjx, int maxobjx, int minobjy, int maxobjy, float imagescale){
    if(!conn) return -1;
    try{
        PositionCalibration positioncalibration=InputToModel(minobjx,maxobjx,minobjy,maxobjy,imagescale);
        calibrationRepository->UpdatePositionCalibration(positioncalibration);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updatePositionCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}


QVariant DatabaseHandler::getHomingCalibration(QString pName){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetHomingCalibration(pName.toStdString())).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getHomingCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
int DatabaseHandler::updateHomingCalibration(QString pName , int xHoming , int yHoming , int zHoming ,int sHoming , int tHoming , int szHoming , int dzHoming){
    if(!conn) return -1;
    try{
        HomingCalibration homingcalibration=InputToModel(pName,xHoming,yHoming,zHoming,sHoming,tHoming,szHoming,dzHoming);
        calibrationRepository->UpdateHomingCalibration(homingcalibration);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateHomingCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariant DatabaseHandler::getAutomationCalibration(){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetAutomationCalibration()).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getAutomationCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
int DatabaseHandler::updateAutomationCalibration(int Obj_offset, int Det_offset, int Det_width, int Det_height, int Det_calib_width, int Det_calib_height){
    if(!conn) return -1;
    try{
        AutomationCalibration automationcalibration=InputToModel(Obj_offset,Det_offset,Det_width,Det_height,Det_calib_width,Det_calib_height);
        calibrationRepository->UpdateAutomationCalibration(automationcalibration);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateAutomationCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}


QVariant DatabaseHandler::getSphericalmatCalibration(int cameratype){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetSphericalmatCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getSphericalmatCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<SphericalmatCalibration> DatabaseHandler::getSphericalmatCalibrationRAW(int cameratype){
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetSphericalmatCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getSphericalmatCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}
////////
int DatabaseHandler::updateSphericalmatVisibleCalibration(float fx, float c1_r2, float cx, float c2_r1, float fy, float cy, float c3_r1, float c3_r2, float c3_r3, int cameratype)
{
    if(!conn) return -1;
    try{
        SphericalmatVisibleCalibration sphericalmatvisiblecalibration=InputToModelVisible(fx,c1_r2,cx,c2_r1,fy,cy,c3_r1,c3_r2,c3_r3,cameratype);
        calibrationRepository->UpdateSphericalmatVisibleCalibration(sphericalmatvisiblecalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateSphericalmatVisibleCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
////////////////////
QVariant DatabaseHandler::getSphericalmatVisibleCalibration(int cameratype)
{
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetSphericalmatVisibleCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getSphericalmatVisibleCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<SphericalmatVisibleCalibration> DatabaseHandler::getSphericalmatVisibleCalibrationRAW(int cameratype)
{
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetSphericalmatVisibleCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getSphericalmatVisibleCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

int DatabaseHandler::updateSphericalmatCalibration(float fx, float c1_r2, float cx, float c2_r1, float fy, float cy, float c3_r1, float c3_r2, float c3_r3, int cameratype){
    if(!conn) return -1;
    try{
        SphericalmatCalibration sphericalmatcalibration=InputToModel(fx,c1_r2,cx,c2_r1,fy,cy,c3_r1,c3_r2,c3_r3,cameratype);
        calibrationRepository->UpdateSphericalmatCalibration(sphericalmatcalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateSphericalmatCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getCropregionCalibration(int cameratype){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetCropRegionCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCropregionCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<CropRegionCalibration> DatabaseHandler::getCropregionCalibrationRAW(int cameratype){
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetCropRegionCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCropregionCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

void DatabaseHandler::updateCropregionVisibleCalibration(int top_left_x, int top_left_y, int bottom_right_x, int bottom_right_y, int cameratype)
{
    if(!conn) return ;
    CropRegionVisibleCalibration cropregionvisiblecalibration = InputToModel_cropVisible(top_left_x,top_left_y,bottom_right_x,bottom_right_y,cameratype);
    calibrationRepository->UpdateCropRegionVisibleCalibration(cropregionvisiblecalibration);
}

QVariant DatabaseHandler::getCropregionVisibleCalibration(int cameratype)
{
    if(!conn) return "";
    return QString(ModelToStr(calibrationRepository->GetCropRegionVisibleCalibration(cameratype)).c_str());
}

std::shared_ptr<CropRegionVisibleCalibration> DatabaseHandler::getCropregionVisibleCalibrationRAW(int cameratype)
{
    if(!conn) return nullptr;
    return calibrationRepository->GetCropRegionVisibleCalibration(cameratype);
}

void DatabaseHandler::updateCropregionCalibration(int top_left_x, int top_left_y, int bottom_right_x, int bottom_right_y, int cameratype){
    if(!conn) return ;
    CropRegionCalibration cropregioncalibration=InputToModel_crop(top_left_x,top_left_y,bottom_right_x,bottom_right_y,cameratype);
    calibrationRepository->UpdateCropRegionCalibration(cropregioncalibration);
}

QVariant DatabaseHandler::getPerspectiveCalibration(int cameratype){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetPerspectiveCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getPerspectiveCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<PerspectiveCalibration> DatabaseHandler::getPerspectiveCalibrationRAW(int cameratype){
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetPerspectiveCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getPerspectiveCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

void DatabaseHandler::updatePerspectiveVisibleCalibration(int top_left_x, int top_left_y, int top_right_x, int top_right_y, int bottom_left_x, int bottom_left_y, int bottom_right_x, int bottom_right_y, int cameratype)
{
    if(!conn) return ;
    PerspectiveVisibleCalibration perspectivevisiblecalibration=InputToModeVisible(top_left_x,top_left_y,top_right_x,top_right_y,bottom_left_x,bottom_left_y,bottom_right_x,bottom_right_y,cameratype);
    calibrationRepository->UpdatePerspectiveVisibleCalibration(perspectivevisiblecalibration);
}

QVariant DatabaseHandler::getPerspectiveVisibleCalibration(int cameratype)
{
    if(!conn) return "";
    return QString(ModelToStr(calibrationRepository->GetPerspectiveVisibleCalibration(cameratype)).c_str());
}

std::shared_ptr<PerspectiveVisibleCalibration> DatabaseHandler::getPerspectiveVisibleCalibrationRAW(int cameratype)
{
    if(!conn) return nullptr;
    return calibrationRepository->GetPerspectiveVisibleCalibration(cameratype);
}

int DatabaseHandler::updatePerspectiveCalibration(int top_left_x, int top_left_y, int top_right_x, int top_right_y, int bottom_left_x, int bottom_left_y, int bottom_right_x, int bottom_right_y, int cameratype){
    if(!conn) return -1;
    try{
        PerspectiveCalibration perspectivecalibration=InputToModel(top_left_x,top_left_y,top_right_x,top_right_y,bottom_left_x,bottom_left_y,bottom_right_x,bottom_right_y,cameratype);
        calibrationRepository->UpdatePerspectiveCalibration(perspectivecalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updatePerspectiveCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}


QVariant DatabaseHandler::getRotationflipCalibration(int cameratype){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetRotationFlipCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getRotationflipCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<RotationFlipCalibration> DatabaseHandler::getRotationflipCalibrationRAW(int cameratype){
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetRotationFlipCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getRotationflipCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

int DatabaseHandler::updateRotationflipVisibleCalibration(int rotate, bool flip_h, bool flip_v, int cameratype)
{
    if(!conn) return -1;
    try{
        RotationFlipVisibleCalibration rotationflipvisiblecalibration=InputToModelVisible(rotate,flip_h,flip_v,cameratype);
        calibrationRepository->UpdateRotationFlipVisibleCalibration(rotationflipvisiblecalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateRotationflipVisibleCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getRotationflipVisibleCalibration(int cameratype)
{
    if(!conn) return "";
    return QString(ModelToStr(calibrationRepository->GetRotationFlipVisibleCalibration(cameratype)).c_str());
}

std::shared_ptr<RotationFlipVisibleCalibration> DatabaseHandler::getRotationflipVisibleCalibrationRAW(int cameratype)
{
    if(!conn) return nullptr;
    return calibrationRepository->GetRotationFlipVisibleCalibration(cameratype);
}

int DatabaseHandler::updateRotationflipCalibration(int rotate, bool flip_h, bool flip_v, int cameratype){
    if(!conn) return -1;
    try{
        RotationFlipCalibration rotationflipcalibration=InputToModel(rotate,flip_h,flip_v,cameratype);
        calibrationRepository->UpdateRotationFlipCalibration(rotationflipcalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateRotationflipCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::updateDistortioncoefCalibration (float k1, float k2, float k3, float p1,float p2,int cameratype){
    if(!conn) return -1;
    try{
        DistortionCoefCalibration distortioncoefcalibration=InputToModel(k1,k2,k3,p1,p2,cameratype);
        calibrationRepository->UpdateDistortionCoefCalibration(distortioncoefcalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateDistortioncoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getDistortioncoefCalibration(int cameratype){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetDistortionCoefCalibration(cameratype)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getDistortioncoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<DistortionCoefCalibration> DatabaseHandler::getDistortioncoefCalibrationRAW(int cameratype){
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetDistortionCoefCalibration(cameratype);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getDistortioncoefCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

void DatabaseHandler::updateDistortioncoefVisibleCalibration(float k1, float k2, float k3, float p1, float p2, int cameratype)
{
    if(!conn) return ;
    DistortionCoefVisibleCalibration distortioncoefvisiblecalibration=InputToModelVisible(k1,k2,k3,p1,p2,cameratype);
    calibrationRepository->UpdateDistortionCoefVisibleCalibration(distortioncoefvisiblecalibration);
}

QVariant DatabaseHandler::getDistortioncoefVisibleCalibration(int cameratype)
{
    if(!conn) return "";
    return QString(ModelToStr(calibrationRepository->GetDistortionCoefVisibleCalibration(cameratype)).c_str());
}

std::shared_ptr<DistortionCoefVisibleCalibration> DatabaseHandler::getDistortioncoefvisibleCalibrationRAW(int cameratype)
{
    if(!conn) return nullptr;
    return calibrationRepository->GetDistortionCoefVisibleCalibration(cameratype);
}

int DatabaseHandler::insertAutomaticShotingcoefCalibration(int x_ofset, int y_ofset, int detector_width, int detector_height,
                                                           int object_ofset,int x1,int y1,int x2,int y2,int x3,int y3,int x4,int y4, QString region_name)
{
    if(!conn) return -1;
    AutomaticShotingCoefCalibration automaticshotingcoefcalibration ;
    automaticshotingcoefcalibration.xOfset =  x_ofset;
    automaticshotingcoefcalibration.yOfset = y_ofset;
    automaticshotingcoefcalibration.detectorWidth = detector_width;
    automaticshotingcoefcalibration.detectorHeight = detector_height;
    automaticshotingcoefcalibration.objectOfset = object_ofset;
    automaticshotingcoefcalibration.x1 = x1;
    automaticshotingcoefcalibration.y1 = y1;
    automaticshotingcoefcalibration.x2 = x2;
    automaticshotingcoefcalibration.y2 = y2;
    automaticshotingcoefcalibration.x3 = x3;
    automaticshotingcoefcalibration.y3 = y3;
    automaticshotingcoefcalibration.x4 = x4;
    automaticshotingcoefcalibration.y4 = y4;
    automaticshotingcoefcalibration.regionName = (region_name).toStdString();
    try{
        calibrationRepository->InsertAutomaticShotingCoefCalibration(automaticshotingcoefcalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::insertAutomaticShotingcoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getAutomaticShotingcoefCalibration()
{
    if(!conn) return -1;
    try{
        return ModelToVecStr(calibrationRepository->GetAutomaticShotingCoefCalibration());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getAutomaticShotingcoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::delelteAutomaticShotingcoefCalibration(QString region_name)
{
    if(!conn) return -1;
    try{
        calibrationRepository->DeleteAutomaticShotingCoefCalibration(region_name.toStdString());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::delelteAutomaticShotingcoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

int DatabaseHandler::updateLocationcoefCalibration(int min_object_x, int min_object_y, int max_object_x, int max_object_y, int object_x, int object_y, int ax , int bx , int ay , int by)
{
    if(!conn) return -1;
    LocationcoefCalibration locationcoefcalibration ;
    locationcoefcalibration.MinObjectX =  min_object_x;
    locationcoefcalibration.MinObjectY = min_object_y;
    locationcoefcalibration.MaxObjectX = max_object_x;
    locationcoefcalibration.MaxObjectY = max_object_y;
    locationcoefcalibration.ObjectX = object_x;
    locationcoefcalibration.ObjectY = object_y;
    locationcoefcalibration.AX = ax;
    locationcoefcalibration.BX = bx;
    locationcoefcalibration.AY = ay;
    locationcoefcalibration.BY = by;
    try{
        calibrationRepository->UpdateLocationCoefCalibration(locationcoefcalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateLocationcoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getLocationcoefCalibration()
{
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetLocationCoefCalibration()).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getLocationCoefCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

//std::shared_ptr<AutomaticShotingCoefCalibration> DatabaseHandler::getAutomaticShotingcoefCalibrationRAW(int cameratype)
//{
//    try{
//        return calibrationRepository ->GetAutomaticShotingCoefCalibration();
//    }
//    catch (const pqxx::pqxx_exception &e){
//        Log("Error : in method DatabaseHandler::getAutomaticShotingcoefCalibrationRAW ");
//        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
//        if (s) Log(s->what());
//        return nullptr;
//    }
//}

int DatabaseHandler::updateDetectorTypeCalibration(QString type , int binning)
{
    if(!conn) return -1;
    DetectorTypeCalibration detectortypecalibration;
    detectortypecalibration.type =  type.toStdString();
    detectortypecalibration.binning = binning ;
    try{
        calibrationRepository->UpdateDetectorTypeCalibration(detectortypecalibration);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateDetectorTypeCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getDetectorTypeCalibration()
{
    if(!conn) return -1;
    try{
        return QString(ModelToStr(calibrationRepository->GetDetectorTypeCalibration()).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getDetectorTypeCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

std::shared_ptr<DetectorTypeCalibration> DatabaseHandler::getDetectorTypeCalibrationRAW()
{
    if(!conn) return nullptr;
    try{
        return calibrationRepository->GetDetectorTypeCalibration();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getDetectorTypeCalibrationRAW ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return nullptr;
    }
}

int DatabaseHandler::updateMinlimitationsCalibration(QString pName , int xMin, int yMin, int zMin, int sMin, int tMin, int szMin, int dzMin, int volMin, int curMin)
{
    try{
        MinLimitations minlimitations=InputToModelMinLimitations(pName, xMin,yMin,zMin,sMin,tMin,szMin,dzMin,volMin,curMin);
        calibrationRepository->UpdateMinlimitationsCalibration(minlimitations);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateMinlimitationsCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariant DatabaseHandler::getMinlimitationsCalibration(QString pName)
{
    try{
        return QString(ModelToStr(calibrationRepository->GetMinlimitationsCalibration(pName.toStdString())).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getMinlimitationsCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::updateMaxlimitationsCalibration(QString pName , int xMax, int yMax, int zMax, int sMax, int tMax, int szMax, int dzMax, int volMax, int curMax)
{
    try{
        MaxLimitations maxlimitations=InputToModelMaxLimitations(pName,xMax,yMax,zMax,sMax,tMax,szMax,dzMax,volMax,curMax);
        calibrationRepository->UpdateMaxlimitationsCalibration(maxlimitations);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updateMaxlimitationsCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
    return 0;
}

QVariant DatabaseHandler::getMaxlimitationsCalibration(QString pName)
{
    try{
        return QString(ModelToStr(calibrationRepository->GetMaxlimitationsCalibration(pName.toStdString())).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getMaxlimitationsCalibration ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}



// this Methode get Serched customers
QVariantList DatabaseHandler::getSearchedCustomerInfo (QString instance) {
    QVariantList  searchedCustomerList;
    if(!conn){
        searchedCustomerList.append(-1);
        return searchedCustomerList;
    }
    try{
        auto customerList = customerRepository->GetSearchedCustomerNameWithId (instance.toUtf8().constData());
        for  (auto i = customerList.begin(); i != customerList.end(); ++i) {
            auto c = i[0].get();
            //detecting Customer to have fit output  depend on customertye
            (c->CustomerType==1)?
                        (searchedCustomerList.append (QString::fromStdString(std::to_string(c->Id)+";"+c->Fname+ " " +c->Lname))):
                        (searchedCustomerList.append (QString::fromStdString(std::to_string(c->Id)+";"+c->CompanyName)));
        }
        return searchedCustomerList;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getSearchedCustomerInfo ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        searchedCustomerList.clear();
        searchedCustomerList.append(-1);//.append(QString::fromStdString( ""+std::to_string(i)+"-"+std::to_string(weak[i])+"" ));
        return searchedCustomerList;// the resulte retrn sorted last 7 days images count    }
    }
}

// becuse use of some Query this mehtodes sent to upper layer
int DatabaseHandler::userUpdateValidation (QString fname, QString lname, QString phone, QString username, QString password, int id){
    if(!conn) return -1;
    return userRepository->UpdateValidation (fname.toUtf8().constData(), lname.toUtf8().constData(), phone.toUtf8().constData(),
                                             username.toUtf8().constData(), password.toUtf8().constData(), id);
}

int DatabaseHandler::roleUpdateValidation (QString name, int access, int id){
    if(!conn) return -1;
    return roleRepository->UpdateValidation (name.toUtf8().constData(), access, id);
}

int DatabaseHandler::customerUpdateValidation(QString fname, QString lname, QString email, QString phone, QString companyName ,
                                              QString economicId, int customerType, int id){
    if(!conn) return -1;
    return customerRepository->UpdateValidation (fname.toUtf8().constData(), lname.toUtf8().constData(), email.toUtf8().constData(),
                                                 phone.toUtf8().constData(), companyName.toUtf8().constData(), economicId.toUtf8().constData(), customerType, id);;
}
int DatabaseHandler::projectUpdateValidation(QString name, int creatorId, int customerId, int id ){
    if(!conn) return -1;
    return projectRepository->UpdateValidation (name.toUtf8().constData(), creatorId, customerId , id );
}

int DatabaseHandler::projectDeleteValidation(int id){
    if(!conn) return -1;
    return projectRepository->GetCertainProjectsImageCount(id);
}

int DatabaseHandler::userDeleteValidation (int id){
    if(!conn) return -1;
    int projectcount = projectRepository->GetProjectCountByCreator (id);
    if (projectcount>0) return -2;
    int usercount = userRepository->RetunRecordCount();
    if (usercount ==1) return -1;
    return 0;
}

int DatabaseHandler::roleDeleteValidation (int id){
    if(!conn) return -1;
    int usercount = userRepository->GetUserCountByRole (id);
    if (usercount>0) return -2;
    int rolecount = roleRepository->RetunRecordCount();
    if (rolecount ==1) return -1;
    return 0;
}

int DatabaseHandler::customrDeleteValidation(int id){
    if(!conn) return 0;
    return projectRepository->GetProjectCountByCustomer(id);
}

int DatabaseHandler::projectInsertValidation(QString name, int creatorId, int customerId){
    if(!conn) return -1;
    return projectRepository->InsertValidation(name.toUtf8().constData(), creatorId , customerId);
}

int DatabaseHandler::customerInsertValidation (QString fname, QString lname, QString email, QString phone ,QString companyName,
                                               QString economicId, int customerType) {
    if(!conn) return -1;
    return customerRepository->InsertValidation (fname.toUtf8().constData(), lname.toUtf8().constData(),
                                                 email.toUtf8().constData(), phone.toUtf8().constData(), companyName.toUtf8().constData(),
                                                 economicId.toUtf8().constData(), customerType );
}

int DatabaseHandler::userInsertValidation (QString fname, QString lname, QString phone, QString username, QString password){
    if(!conn) return -1;
    return userRepository->InsertValidation (fname.toUtf8().constData(), lname.toUtf8().constData(),
                                             phone.toUtf8().constData(), username.toUtf8().constData(), password.toUtf8().constData());
}

int DatabaseHandler::roleInsertValidation (QString name, int access){
    if(!conn) return -1;
    return roleRepository->InsertValidation (name.toUtf8().constData(), access);
}

//This Method Insert Defulte user
int DatabaseHandler::defaultUserHandler () {
    if(!conn) return -1;
    auto user =InputToModel (QString::fromStdString ("مدیر"), QString::fromStdString ("مدیر"), QString::fromStdString ("110"), QString::fromStdString ("admin"),
                             QString::fromStdString ("admin"), 1);
    try{
        if (userRepository->RetunRecordCount () == 0){
            userRepository->Insert (user);
        }
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::defaultUserHandler ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::getCertainProjectsImageCount(int Project_id){
    if(!conn) return -1;
    try{
        return projectRepository->GetCertainProjectsImageCount(Project_id);
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getCertainProjectsImageCount ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

int DatabaseHandler::databaseConnectionStatus(){
    if(!conn) {
        try{
        conn = std::make_shared<pqxx::connection>(connectionString);
        }
        catch(...){

        }
        if(!conn) return -1;
        conn->disconnect();
    }
    return 0;
}

int DatabaseHandler::databaseStructCorrect(){
        pqxx::nontransaction test (*conn.get());
        pqxx::result R (test.exec (databaseStructCorrect_query));
        return 0;
}

int DatabaseHandler::getUserFromLogin(QString username  , QString password){
    if(!conn) return -2;
    try{
        auto loginedUser = userRepository->findUserByUsername(username.toUtf8().constData() , password.toUtf8().constData());

        if (loginedUser->Id == 0){
            LoginedUser.Id =0;
        }
        else{
            LoginedUser.Fname =loginedUser->Fname;
            LoginedUser.Lname = loginedUser->Lname;
            LoginedUser.Username =loginedUser->Username;
            LoginedUser.Id = loginedUser->Id;
            LoginedUser.Roleid = loginedUser->Roleid;
        }
        return loginedUser->Id;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getUserFromLogin ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        LoginedUser.Id =0;
        return -1;
    }
}

QVariant DatabaseHandler::getOnlineUserAccess(){
    if(!conn) return -1;
    try{
        return QString(ModelToStr(roleRepository->GetById(LoginedUser.Roleid)).c_str());
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getOnlineUserInfo ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        LoginedUser.Id =0;
        return -1;
    }
}

int DatabaseHandler::updatePlugins(QString plug)
{
    if(!conn) return -1;
    Plugins plugins;
    plugins.Plug =  plug.toStdString();
    try{
        calibrationRepository->UpdatePlugins(plugins);
        return 0;
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::updatePlugins ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}

QVariant DatabaseHandler::getPlugins()
{
    if(!conn) return -1;
    try{
        return ModelToStr(calibrationRepository->GetPlugins()).c_str();
    }
    catch (const pqxx::pqxx_exception &e){
        Log("Error : in method DatabaseHandler::getPlugins ");
        const pqxx::sql_error *s=dynamic_cast<const pqxx::sql_error*>(&e.base());
        if (s) Log(s->what());
        return -1;
    }
}
