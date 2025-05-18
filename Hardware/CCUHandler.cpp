#include "Hardware/CCUHandler.h"
#include <iostream>
#include <jsoncpp/json/json.h>

CCUHandler::CCUHandler() : ccuRequestHandler(new CCURequestHandler(5002))
{
    setDebugMode(DEBUG_MODE) ;
    auto databaseHandler = std::make_unique<DatabaseHandler>() ;
    QVariant AutomaticShotingCoefs = databaseHandler->getAutomaticShotingcoefCalibration() ;
    if(AutomaticShotingCoefs==-1){
        emit signalRunTimeError("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۲)");
    }
    else{
        Json::Reader reader;
        Json::Value root;
        reader.parse((AutomaticShotingCoefs.toString()).toStdString(), root, true);
        this -> detlenx = root["xOfset"].asInt() ;
        this -> detleny = root["yOfset"].asInt() ;
        this-> detectorWidth = root["detectorWidth"].asInt() ;
        this-> detectorHeight = root["detectorHeight"].asInt() ;
        this -> objectOffset =root["objectOfset"].asInt() ;
    }
    states[KIND_OBJECT_X] = State{};
    states[KIND_OBJECT_Y] = State{};
    tasksCleared = false;
}

void CCUHandler::Log(std::string msg)
{
#if defined DEBUG_CCU || defined DEBUG
    std::cout << "ccu handler log: " << msg << std::endl;
#endif
}

bool CCUHandler::setPoints(int P1x , int P1y ,int P2x , int P2y ,int P3x , int P3y ,int P4x , int P4y){
    if(P1x>MAX_OBJECT_X || P2x>MAX_OBJECT_X || P3x>MAX_OBJECT_X || P4x>MAX_OBJECT_X )
        return false;
    if(P1x<MIN_OBJECT_X || P2x<MIN_OBJECT_X || P3x<MIN_OBJECT_X || P4x<MIN_OBJECT_X )
        return false;
    if(P1y>MAX_OBJECT_Y || P2y>MAX_OBJECT_Y || P3y>MAX_OBJECT_Y || P4y>MAX_OBJECT_Y )
        return false;
    if(P1y<MIN_OBJECT_Y || P2y<MIN_OBJECT_Y || P3y<MIN_OBJECT_Y || P4y<MIN_OBJECT_Y )
        return false;

    this->P1 = cv::Point(P1x, P1y);
    this->P2 = cv::Point(P2x, P2y);
    this->P3 = cv::Point(P3x, P3y);
    this->P4 = cv::Point(P4x, P4y);

    return true;
}

void CCUHandler::SLOT_NEWORDER(QString type)
{
    Log("new order message recieved: type:" + type.toStdString());

}

bool taskDone(int currentPosition , int targetPosition , int telorance) {
    if (abs(currentPosition - targetPosition) < telorance) return true ;
    return false ;
}

void CCUHandler::SLOT_MOVEFINISH(QString type, QString kind, QString sign, double situation)
{
    Log("move finish message recieved: type:" + type.toStdString() +
        ", kind:" + kind.toStdString() +
        ", sign:" + sign.toStdString() +
        ", situation:" + std::to_string(situation*10));

    // Get project name
    auto armanClass = std::make_unique<ArmanClass>() ;
    QString projectName = armanClass->getPluginname() ;

    // if homing of any motors is done, we set this true
    bool isHomedAny = false;


    // if initiallization of any motors is done, we set this true
    bool isInitiallizedAny = false;

    // if stitch movement of x or y motors is done, we set this true
    bool isStitchMoveDoneAny = false;

    // check the kind and update the last state
    // also check if the previous movement state was initiallize, update the isInitiallized
    if(kind == "x")
    {
        if((states[KIND_OBJECT_X].movementState == STATE_INITIALLIZE) && taskDone(situation*10 , states[KIND_OBJECT_X].initPosition , TOLERANCE)) {
            states[KIND_OBJECT_X].isInitiallized = true;
            isInitiallizedAny = true;
            states[KIND_OBJECT_X].movementState = STATE_IDLE;

        } else if((states[KIND_OBJECT_X].movementState == STATE_HOMING) && taskDone(situation*10 , states[KIND_OBJECT_X].homePosition , TOLERANCE)) {
            states[KIND_OBJECT_X].isHomed = true;
            isHomedAny = true;
            states[KIND_OBJECT_X].movementState = STATE_IDLE;

        } else if((states[KIND_OBJECT_X].movementState == STATE_STITCH) && taskDone(situation*10 , states[KIND_OBJECT_X].stitchPosition , TOLERANCE)) {
            states[KIND_OBJECT_X].isStitchMoveDone = true;
            isStitchMoveDoneAny = true;
            states[KIND_OBJECT_X].movementState = STATE_IDLE;
        }

        states[KIND_OBJECT_X].position = situation*10;

        // emit update object x signal and send the reached X
        emit signalUpdateObjectMoveX(situation*10);
    }
    else if(kind == "y")
    {
        if((states[KIND_OBJECT_Y].movementState == STATE_INITIALLIZE) && taskDone(situation*10 , states[KIND_OBJECT_Y].initPosition , TOLERANCE)) {
            states[KIND_OBJECT_Y].isInitiallized = true;
            isInitiallizedAny = true;
            states[KIND_OBJECT_Y].movementState = STATE_IDLE;

        } else if((states[KIND_OBJECT_Y].movementState == STATE_HOMING) && taskDone(situation*10 , states[KIND_OBJECT_Y].homePosition , TOLERANCE)) {
            states[KIND_OBJECT_Y].isHomed = true;
            isHomedAny = true;
            states[KIND_OBJECT_Y].movementState = STATE_IDLE;

        } else if((states[KIND_OBJECT_Y].movementState == STATE_STITCH) && taskDone(situation*10 , states[KIND_OBJECT_Y].stitchPosition , TOLERANCE)) {
            states[KIND_OBJECT_Y].isStitchMoveDone = true;
            isStitchMoveDoneAny = true;
            states[KIND_OBJECT_Y].movementState = STATE_IDLE;
        }

        states[KIND_OBJECT_Y].position = situation*10;

        // emit update object y signal and send the reached Y
        emit signalUpdateObjectMoveY(situation*10);
    }

    // check the `isHomedAny` and all of the `isHomed` field of motors
    if(isHomedAny &&
            states[KIND_OBJECT_X].isHomed &&
            states[KIND_OBJECT_Y].isHomed)
    {
        emit signalHomingDone();
    }

    // check the `isInitiallizedAny` and all of the `isInitiallized` field of motors
    if(isInitiallizedAny &&
            states[KIND_OBJECT_X].isInitiallized &&
            states[KIND_OBJECT_Y].isInitiallized)
    {
        emit signalInitiallizeDone();
    }

    // check the `isStitchedAny` and `isStitchMoved` of the x and y motors
    if(isStitchMoveDoneAny &&
            states[KIND_OBJECT_X].isStitchMoveDone &&
            states[KIND_OBJECT_Y].isStitchMoveDone)
    {
        auto x = states[KIND_OBJECT_X].position;
        auto y = states[KIND_OBJECT_Y].position;

        emit signalTaskDone(x, y);
    }

}

void CCUHandler::SLOT_OUTRANGE(QString type, QString kind, int upperBound, int lowerBound)
{

}

void CCUHandler::SLOT_BACK_DOOR(QString type, bool doorOpen)
{

}

void CCUHandler::SLOT_DOOR(QString type, bool doorToOpen, bool doorToClose, bool doorOpen, bool doorClose, bool doorNeither)
{
    Log("door message recieved: type:" + type.toStdString() +
        ", doorToOpen:" + std::to_string(doorToOpen) +
        ", doorToClose:" + std::to_string(doorToClose) +
        ", doorOpen:" + std::to_string(doorOpen) +
        ", doorClose:" + std::to_string(doorClose) +
        ", doorNeither:" + std::to_string(doorNeither));

    if (doorOpen)
    {
        this->states[KIND_DOOR].movementState = STATE_IDLE;
        this->states[KIND_DOOR].position = 1;
        emit signalUpdateDoor(true);
    }

    else if (doorClose)
    {
        this->states[KIND_DOOR].movementState = STATE_IDLE;
        this->states[KIND_DOOR].position = 0;
        emit signalUpdateDoor(false);
    }
}

void CCUHandler::SLOT_EMS(QString type, bool pressed)
{
    Log("EMS message recieved: type:" + type.toStdString() +
        ", EMS button pressed :" + std::to_string(pressed) );

    if (pressed)
    {
        this->emsPressed = true;
        emit signalUpdateEMS(true);
    }
    else
    {
        this->emsPressed = false;
        emit signalUpdateEMS(false);
    }

}

bool CCUHandler::getDebugMode()
{
    return (DEBUG_MODE)? true : false;
}

bool CCUHandler::setDebugMode(bool mode)
{
    if (mode) {
        return ccuRequestHandler->debugMode(1 , CCU_Version);
    } else {
        return ccuRequestHandler->debugMode(0 , CCU_Version);
    }
}

bool CCUHandler::cState()
{
    return ccuRequestHandler->cState(CCU_Version);
}

void CCUHandler::homing()
{
    // seting new location paameter from data base .
    auto databaseHandler = std::make_unique<DatabaseHandler>() ;

    auto armanClass = std::make_unique<ArmanClass>() ;
    QString projectName = armanClass->getPluginname() ;

    QVariant homingValues = databaseHandler->getHomingCalibration(projectName);
    Json::Reader reader;
    Json::Value root;
    reader.parse((homingValues.toString()).toStdString(), root, true);
    this -> homingX = root["xHoming"].asInt() ;
    this -> homingY = root["yHoming"].asInt() ;
    this -> homingZ = root["zHoming"].asInt() ;
    this -> homingS = root["sHoming"].asInt() ;
    this -> homingT = root["tHoming"].asInt() ;
    this -> homingSZ = root["szHoming"].asInt()  ;
    this -> homingDZ = root["dzHoming"].asInt()  ;

    // make homed all of the motors and set the last state to init
    if(moveObjectXY(this -> homingX,this -> homingY))
    {
        states[KIND_OBJECT_X].movementState = STATE_HOMING;
        states[KIND_OBJECT_Y].movementState = STATE_HOMING;

        states[KIND_OBJECT_X].homePosition = this -> homingX ;
        states[KIND_OBJECT_Y].homePosition = this -> homingY ;
    }


    // we've calculated and founded that when homing done, the magnification will be `5.5`
    this->Magnification = 5.0;

    resetHoming();
    //emit signalHomingDone();
}

void CCUHandler::initializeAll()
{
    // initiallize all of the motors and set the last state to init
    if(ccuRequestHandler->InitializeAll(CCU_Version))
    {
        states[KIND_OBJECT_X].movementState = STATE_INITIALLIZE;
        states[KIND_OBJECT_Y].movementState = STATE_INITIALLIZE;

        states[KIND_OBJECT_X].initPosition = INIT_X ;
        states[KIND_OBJECT_Y].initPosition = INIT_Y ;
    }
    resetInitiallize();
}

bool CCUHandler::doorOpen()
{
    // try to request to ccu and if it done successfully update the state
    if(ccuRequestHandler->DoorOpen(CCU_Version))
    {
        this->states[KIND_DOOR].movementState = STATE_MOVING;
        //this->states[KIND_DOOR].position = 1;
        return true;
    }
    else
    {
        return false;
    }
}

bool CCUHandler::doorClose()
{
    // try to request to ccu and if it done successfully update the state
    if(ccuRequestHandler->DoorClose(CCU_Version))
    {
        this->states[KIND_DOOR].movementState = STATE_MOVING;
        //this->states[KIND_DOOR].position = 0;
        return true;
    }
    else
    {
        return false;
    }
}

bool CCUHandler::moveObjectX(int x)
{
    //if the last state of motor was init, we shouldn't move
    if(states[KIND_OBJECT_X].movementState == STATE_INITIALLIZE)
    {
        return false;
    }

    // try to request to ccu and if it done successfully update the state
    if(ccuRequestHandler->SetPointObjectX(x , CCU_Version))
    {
        this->states[KIND_OBJECT_X].position = x;
        this->states[KIND_OBJECT_X].movementState = STATE_MOVING;
        return true;
    }
    else
    {
        return false;
    }
}

bool CCUHandler::startXMovement(bool dir)
{
    return ccuRequestHandler->StartXMovement(dir , CCU_Version);
}

bool CCUHandler::stopXMovement()
{
    return ccuRequestHandler->StopXMovement(CCU_Version);
}
bool CCUHandler::moveObjectXY(int  x , int  y)
{
    //if the last state of motor was init, we shouldn't move
    if(states[KIND_OBJECT_Y].movementState == STATE_INITIALLIZE || states[KIND_OBJECT_X].movementState == STATE_INITIALLIZE )
    {
        return false;
    }
    if(ccuRequestHandler->SetPointXY(CCU_Version , x , y))
    {
        states[KIND_OBJECT_X].position = x;
        states[KIND_OBJECT_X].movementState = STATE_MOVING;

        states[KIND_OBJECT_Y].position = y;
        states[KIND_OBJECT_Y].movementState = STATE_MOVING;
        return true;
    }
    else
    {
        return false;
    }

}

bool CCUHandler::moveObjectY(int y)
{
    //if the last state of motor was init, we shouldn't move
    if(states[KIND_OBJECT_Y].movementState == STATE_INITIALLIZE)
    {
        return false;
    }

    // try to request to ccu and if it done successfully update the state
    if(ccuRequestHandler->SetPointObjectY(y , CCU_Version))
    {
        states[KIND_OBJECT_Y].position = y;
        states[KIND_OBJECT_Y].movementState = STATE_MOVING;
        return true;
    }
    else
    {
        return false;
    }
}


bool CCUHandler::startYMovement(bool dir)
{
    return ccuRequestHandler->StartYMovement(dir , CCU_Version);
}

bool CCUHandler::stopYMovement()
{
    return ccuRequestHandler->StopYMovement(CCU_Version);
}

bool CCUHandler::setWD(bool value)
{
    return ccuRequestHandler->SetWD(value , CCU_Version);
}

bool CCUHandler::setRGB(bool value)
{
    return ccuRequestHandler->SetRGB(value , CCU_Version);
}

bool CCUHandler::isHomingDone()
{
    if(DEBUG_MODE) return true;
    // return true if all of the motors areinitiallized successfully
    return (states[KIND_OBJECT_X].isHomed &&
            states[KIND_OBJECT_Y].isHomed);
}

bool CCUHandler::isInitiallizeDone()
{
    if(DEBUG_MODE) return true;
    // return true if all of the motors areinitiallized successfully
    return (states[KIND_OBJECT_X].isInitiallized &&
            states[KIND_OBJECT_Y].isInitiallized);
}

bool CCUHandler::isHoming()
{
    if(DEBUG_MODE) return true;
    // return if event one of the motors is homing now
    return (states[KIND_OBJECT_X].movementState == STATE_HOMING ||
            states[KIND_OBJECT_Y].movementState == STATE_HOMING);
}

bool CCUHandler::isIntiallizing()
{
    // return if even one of the motors is initiallizing now
    return (states[KIND_OBJECT_X].movementState == STATE_INITIALLIZE ||
            states[KIND_OBJECT_Y].movementState == STATE_INITIALLIZE);
}

void CCUHandler::resetHoming()
{
    states[KIND_OBJECT_X].isHomed = false;
    states[KIND_OBJECT_Y].isHomed = false;
}

void CCUHandler::resetInitiallize()
{
    states[KIND_OBJECT_X].isInitiallized = false;
    states[KIND_OBJECT_Y].isInitiallized = false;
}
void CCUHandler::resetStitchMove()
{
    states[KIND_OBJECT_X].isStitchMoveDone = false;
    states[KIND_OBJECT_Y].isStitchMoveDone = false;
}

float CCUHandler::getMagnification()
{
    return Magnification;
}

QVariantList CCUHandler::getStates()
{
    auto result = QVariantList();

    auto vList = std::vector<int>{
            KIND_OBJECT_X,
            KIND_OBJECT_Y,
            KIND_DOOR
};


    for (auto i = vList.begin(); i != vList.end(); i++)
    {
        auto index = *i;
        auto object = fmt::format(
                    "{{"
                    "           \"code\": {},"
                    "           \"state\": {{"
                    "               \"position\": {},"
                    "               \"movementState\": \"{}\","
                    "               \"isInitiallized\": {},"
                    "               \"isHomed\": {},"
                    "               \"isStitchMoveDone\": {}"
                    "           }}"
                    "}}",
                    index,
                    this->states[index].position,
                    this->states[index].movementState,
                    this->states[index].isInitiallized,
                    this->states[index].isHomed,
                    this->states[index].isStitchMoveDone
                    );

        result.append(QString::fromStdString(object.c_str()));
    }

    return result;
}

float CCUHandler::getImageScale()
{
    return IMAGE_SCALE;
}

int CCUHandler::getMinObjectX()
{
    return MIN_OBJECT_X;

}

int CCUHandler::getMinObjectY()
{
    return MIN_OBJECT_Y;

}

int CCUHandler::getMaxObjectX()
{
    return MAX_OBJECT_X;
}

int CCUHandler::getMaxObjectY()
{
    return MAX_OBJECT_Y;
}

bool CCUHandler::isDoorOpen()
{
    return this->states[KIND_DOOR].position == 1;
}

bool CCUHandler::isEmergencyButtonPressed()
{
    return this->emsPressed;
}

int CCUHandler::getObjectX()
{
    return  this->states[KIND_OBJECT_X].position;
}

int CCUHandler::getObjectY()
{
    return this->states[KIND_OBJECT_Y].position;
}

int CCUHandler::getDTByTetta(int tetta)
{
    return 180;
}

int CCUHandler::getGTByTetta(int tetta)
{
    return 104;
}

int CCUHandler::getDHByTetta(int tetta)
{
    return 600;
}

int CCUHandler::getObjectOffset() const
{
    return objectOffset;
}

void CCUHandler::setObjectOffset(int newObject_offset)
{
    objectOffset = newObject_offset;
}

int CCUHandler::getDetleny() const
{
    return detleny;
}

void CCUHandler::setDetleny(int newDetleny)
{
    detleny = newDetleny;
}

float CCUHandler::getDetectorHeight() const
{
    return detectorHeight;
}

void CCUHandler::setDetectorHeight(float newDetector_height)
{
    detectorHeight = newDetector_height;
}

float CCUHandler::getDetectorWidth() const
{
    return detectorWidth;
}

void CCUHandler::setDetectorWidth(float newDetector_width)
{
    detectorWidth = newDetector_width;
}

void CCUHandler::setDetIenx(int newDetIenx)
{
    detlenx = newDetIenx;
}

int CCUHandler::getDetIenx() const
{
    return detlenx;
}

int CCUHandler::calcGDD(int zm_gt, int z0_dt_tetta)
{
    return zm_gt + z0_dt_tetta;
}

float CCUHandler::calcMc(int gdd, int z0_gt_tetta, int tetta, int h0)
{
    return gdd / (z0_gt_tetta + (1 - cos(tetta)) * h0);
}

CCUHandler::Task create_movment_task(int xOffset, int yOffset, int i, int j, int detector_width, int detector_height)
{
    CCUHandler::Task t;
    t.type = CCUHandler::TaskType::Movement;
    t.x = i * detector_width + xOffset ;
    t.y = j * detector_height + yOffset ;

    if (t.x < 0) {
        t.x = 0 ;
    }

    if (t.y < 0) {
        t.y = 0 ;
    }

    std::cout << "ccu handler log: " << "CREATE_MOVEMENT_TASK:" << std::endl;
    std::cout << "ccu handler log: " << "t.x:" + std::to_string(t.x) << std::endl;
    std::cout << "ccu handler log: " << "t.y:" + std::to_string(t.y) << std::endl;

    std::cout << "ccu handler log: " << "i:" + std::to_string(i) << std::endl;
    std::cout << "ccu handler log: " << "j:" + std::to_string(j) << std::endl;


    return t;
}

void CCUHandler::startAutoCapture(int xOffset, int yOffset, int object_width, int object_height)
{
    try{
        Log("start auto capture");
        tasksCleared = false;

        tasks.push_back(create_movment_task(0, 0, this->P1.x, this->P1.y, 1, 1));
        tasks.push_back(create_movment_task(0, 0, this->P2.x, this->P2.y, 1, 1));
        tasks.push_back(create_movment_task(0, 0, this->P3.x, this->P3.y, 1, 1));
        tasks.push_back(create_movment_task(0, 0, this->P4.x, this->P4.y, 1, 1));

        std::cout<<"START AUTO"<<this->P1.x<<" "<<this->P1.y<<","<<this->P2.x<<" "<<this->P2.y<<","<<this->P3.x<<" "<<this->P3.y<<","<<this->P4.x<<" "<<this->P4.y<<std::endl;

        emit signalStitchStart(2 , 2);

        // at last start doing task
        doTask();
    } catch(std::exception &e) {
        Log("the parameter for automatic shoting is wronge!! " + std::string(e.what()));
        emit signalStitchFaildToStart() ;
    }
}

void CCUHandler::stopAutoCapture()
{
    Log("stop auto capture");

    // clear the `tasks` vector
    tasks.clear();
    tasksCleared = true;
}

void CCUHandler::doTask()
{
    // first check the vector to have one task at least
    if (tasks.empty())
    {
        Log("tasks is empty");
        if(tasksCleared){
            emit signalStitchStop();
            return;
        }
        emit signalStitchDone();
        return;
    }

    auto task = tasks[0];
    // call ccu api to move
    // ccuRequestHandler->...

    // move x
    if(!ccuRequestHandler->SetPointObjectX(task.x , CCU_Version))
    {
        emit signalTaskFailed(QString::fromUtf8("خطا در حرکت در راستای طول"));
        return;
    }

    if(!ccuRequestHandler->SetPointObjectY(task.y , CCU_Version))
    {
        emit signalTaskFailed(QString::fromUtf8("خطا در حرکت در راستای عرض"));
        return;
    }

    Log("MOVE TO STITCH: COUNT: " + std::to_string(tasks.size()));
    Log("MOVE TO STITCH: X:" + std::to_string(task.x));
    Log("MOVE TO STITCH: Y:" + std::to_string(task.y));

    // update the last state of y and x object
    states[KIND_OBJECT_X].position = task.x;
    states[KIND_OBJECT_Y].position = task.y;
    states[KIND_OBJECT_X].stitchPosition = task.x;
    states[KIND_OBJECT_Y].stitchPosition = task.y;
    states[KIND_OBJECT_X].movementState = STATE_STITCH;
    states[KIND_OBJECT_Y].movementState = STATE_STITCH;

    // reset states of x and y for stitch movement flag
    resetStitchMove();


    // at last remove the first element from vector
    tasks.erase(tasks.begin());
}
