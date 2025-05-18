#include "pcbi/Hardware/GCUHandler.h"



GCUHandler::GCUHandler() : gcuRequestHandler(new GCURequestHandler(5001)), qTimer(this)
{
    connect(&qTimer, &QTimer::timeout, this, &GCUHandler::SLOT_TIMER);
    qTimer.setInterval(1000);
}


void GCUHandler::Log(std::string msg)
{
#if defined DEBUG_GCU || defined DEBUG
    std::cout << "gcu handler log: " << msg << std::endl;
#endif
}


bool GCUHandler::start()
{
    auto success = gcuRequestHandler->SendStart();

    // if the api request successfully done, just return true
    if(success) {
        // this line of code must be commented, after feedback implementation
        //this->Mode = GeneratorMode::On;

        return true;
    }
    else
    {
        return false;
    }
}

bool GCUHandler::stop()
{
    auto success = gcuRequestHandler->SendStop();

    // if the api request successfully done, just return true
    if(success) {
        // this line of code must be commented, after feedback implementation
        //this->Mode = GeneratorMode::Off;

        return gcuRequestHandler-> SendFlOn();
    }
    else
    {
        return false;
    }
}

bool GCUHandler::leakCheck()
{
    return gcuRequestHandler->SendLeakCheck();
}

bool GCUHandler::cancelLeakCheck()
{
    return gcuRequestHandler->SendLeakCheck();
}

bool GCUHandler::coolDown()
{
    return gcuRequestHandler->SendCoolDown();
}

bool GCUHandler::warmUp()
{
    return gcuRequestHandler->SendWarmUp();
}

bool GCUHandler::setVoltage(int vol)
{
    auto success = gcuRequestHandler->SendVoltage(vol);

    // if the api request successfully done, update the state
    if(success) {
        this->Voltage = vol;
        return true;
    }
    else
    {
        return false;
    }
}

bool GCUHandler::setCurrent(int curr)
{
    auto success = gcuRequestHandler->SendCurrent(curr);

    // if the api request successfully done, update the state
    if (success) {
        this->Current = curr;
        return true;
    }
    else
    {
        return false;
    }
}


bool GCUHandler::setLoggingMode(int mode)
{
    auto success = gcuRequestHandler->SendMode(mode);

    // if the api request successfully done, update the state
    if(success)
    {
        return true;
    }
    else
    {
        return false;
    }
}

int GCUHandler::getVoltage()
{
    return this->Voltage;
}

int GCUHandler::getCurrent()
{
    return this->Current;
}

int GCUHandler::getMode()
{
    return (DEBUG_MODE)?(GeneratorMode::On):this->Mode;
}

QVariant GCUHandler::getStatus()
{
    auto object = fmt::format(
                "{{"
                "           \"SW_Flmnt_ON_Lgal\": {},"
                "           \"SW_Flmnt_ON\": {},"
                "           \"SW_Flmnt_StndBy\": {},"
                "           \"SW_HV_ON_Lgal\": {},"
                "           \"SW_HV_ON\": {},"
                "           \"SW_XRay\": {},"
                "           \"SW_HV_Reg_OK\": {},"
                "           \"SW_CR_Reg_OK\": {},"
                "           \"SW_eeprom_erase\": {},"
                "           \"SW_Audio_Alarm\": {},"
                "           \"SW_Mos_Fan_ON\": {},"
                "           \"SW_Tube_Fan_ON\": {},"
                "           \"SW_WiFi_ON\": {},"
                "           \"SW_LeakCheck\": {},"
                "           \"SW_Warmup\": {}"
                "}}",

                this->status.SW_Flmnt_ON_Lgal ,
                this->status.SW_Flmnt_ON ,
                this->status.SW_Flmnt_StndBy ,
                this->status.SW_HV_ON_Lgal ,
                this->status.SW_HV_ON ,
                this->status.SW_XRay ,
                this->status.SW_HV_Reg_OK ,
                this->status.SW_CR_Reg_OK ,
                this->status.SW_eeprom_erase ,
                this->status.SW_Audio_Alarm ,
                this->status.SW_Mos_Fan_ON ,
                this->status.SW_Tube_Fan_ON ,
                this->status.SW_WiFi_ON ,
                this->status.SW_LeakCheck ,
                this->status.SW_Warmup
                );

    return QString::fromStdString(object.c_str());
}

QVariant GCUHandler::getError()
{
    auto object = fmt::format(
                "{{"
                "           \"SW_Interlock_Open\": {},"
                "           \"SW_Interlock_Opened\": {},"
                "           \"SW_Seasoning_ND\": {},"
                "           \"SW_Maintanance\": {},"
                "           \"SW_Tube_Leakage\": {},"
                "           \"SW_CR_Fdback_Err\": {},"
                "           \"SW_HV_Fdback_Err\": {},"
                "           \"SW_Commnication\": {},"
                "           \"SW_CR_CrtclOvr\": {},"
                "           \"SW_CR_Overshoot\": {},"
                "           \"SW_HV_CrtclOvr\": {},"
                "           \"SW_HV_Overshoot\": {},"
                "           \"SW_CrtclAsymtry\": {},"
                "           \"SW_Asymmetry\": {},"
                "           \"SW_Tube_Temp\": {},"
                "           \"SW_Mos_Temp\": {},"
                "           \"SW_Tube_Connect\": {},"
                "           \"SW_Arcing\": {},"
                "           \"SW_AC_Error\": {},"
                "           \"SW_Supply_Error\": {},"
                "           \"SW_Memory_Error\": {}"
                "}}",
                    this->error.SW_Interlock_Open,
                    this->error.SW_Interlock_Opened,
                    this->error.SW_Seasoning_ND,
                    this->error.SW_Maintanance,
                    this->error.SW_Tube_Leakage,
                    this->error.SW_CR_Fdback_Err,
                    this->error.SW_HV_Fdback_Err,
                    this->error.SW_Commnication,
                    this->error.SW_CR_CrtclOvr,
                    this->error.SW_CR_Overshoot,
                    this->error.SW_HV_CrtclOvr,
                    this->error.SW_HV_Overshoot,
                    this->error.SW_CrtclAsymtry,
                    this->error.SW_Asymmetry,
                    this->error.SW_Tube_Temp,
                    this->error.SW_Mos_Temp,
                    this->error.SW_Tube_Connect,
                    this->error.SW_Arcing,
                    this->error.SW_AC_Error,
                    this->error.SW_Supply_Error,
                    this->error.SW_Memory_Error
                );

    return QString::fromStdString(object.c_str());
}

bool GCUHandler::isDoorOpen()
{
    return this->doorMode == DoorMode::Open;
}

bool GCUHandler::isAllowedTurnOn()
{
    return this->AllowedTurnOn;
}

std::map<std::string, std::string> GCUHandler::parseMessage(const std::string &msg)
{
    Json::Reader reader;
    Json::Value root;

    reader.parse(msg, root, true);

    std::map<std::string, std::string> m;
    if(!root.isArray())
    {
        Log("parseMessage need a json array for parsing");
        return m;
    }

    for (int i = 0; i < root.size(); ++i)
    {
        auto key = root[i]["key"].asString();
        auto value = root[i]["value"].asString();
        m[key] = value;
    }

    return m;
}

void GCUHandler::fillStatus(const std::map<std::string, std::string> &values)
{
    this->status = GCUStatus();

    for (auto item = values.begin(); item != values.end(); item++)
    {

        if (item->first == "SW_Flmnt_ON_Lgal") this->status.SW_Flmnt_ON_Lgal = true;

        else if (item->first == "SW_Flmnt_ON") this->status.SW_Flmnt_ON = true;

        else if (item->first == "SW_Flmnt_StndBy") this->status.SW_Flmnt_StndBy = true;

        else if (item->first == "SW_HV_ON_Lgal") this->status.SW_HV_ON_Lgal = true;

        else if (item->first == "SW_HV_ON") this->status.SW_HV_ON = true;

        else if (item->first == "SW_XRay") this->status.SW_XRay = true;

        else if (item->first == "SW_HV_Reg_OK") this->status.SW_HV_Reg_OK = true;

        else if (item->first == "SW_CR_Reg_OK") this->status.SW_CR_Reg_OK = true;

        else if (item->first == "SW_eeprom_erase") this->status.SW_eeprom_erase = true;

        else if (item->first == "SW_Audio_Alarm") this->status.SW_Audio_Alarm = true;

        else if (item->first == "SW_Mos_Fan_ON") this->status.SW_Mos_Fan_ON = true;

        else if (item->first == "SW_Tube_Fan_ON") this->status.SW_Tube_Fan_ON= true;

        else if (item->first == "SW_WiFi_ON") this->status.SW_WiFi_ON = true;

        else if (item->first == "SW_LeakCheck") this->status.SW_LeakCheck = true;

        else if (item->first == "SW_Warmup") this->status.SW_Warmup = true;

    }
}

void GCUHandler::fillError(const std::map<std::string, std::string> &values)
{
    this->error = GCUError();

    for (auto item = values.begin(); item != values.end(); item++)
    {

        if (item->first == "SW_Interlock_Open") this->error.SW_Interlock_Open = true;

        else if (item->first == "SW_Interlock_Opened") this->error.SW_Interlock_Opened = true;

        else if (item->first == "SW_Seasoning_ND") this->error.SW_Seasoning_ND = true;

        else if (item->first == "SW_Maintanance") this->error.SW_Maintanance = true;

        else if (item->first == "SW_Tube_Leakage") this->error.SW_Tube_Leakage = true;

        else if (item->first == "SW_CR_Fdback_Err") this->error.SW_CR_Fdback_Err = true;

        else if (item->first == "SW_HV_Fdback_Err") this->error.SW_HV_Fdback_Err = true;

        else if (item->first == "SW_Commnication") this->error.SW_Commnication = true;

        else if (item->first == "SW_CR_CrtclOvr") this->error.SW_CR_CrtclOvr = true;

        else if (item->first == "SW_CR_Overshoot") this->error.SW_CR_Overshoot = true;

        else if (item->first == "SW_HV_CrtclOvr") this->error.SW_HV_CrtclOvr = true;

        else if (item->first == "SW_HV_Overshoot") this->error.SW_HV_Overshoot = true;

        else if (item->first == "SW_CrtclAsymtry") this->error.SW_CrtclAsymtry = true;

        else if (item->first == "SW_Asymmetry") this->error.SW_Asymmetry = true;

        else if (item->first == "SW_Tube_Temp") this->error.SW_Tube_Temp = true;

        else if (item->first == "SW_Mos_Temp") this->error.SW_Mos_Temp = true;

        else if (item->first == "SW_Tube_Connect") this->error.SW_Tube_Connect = true;

        else if (item->first == "SW_Arcing") this->error.SW_Arcing = true;

        else if (item->first == "SW_AC_Error") this->error.SW_AC_Error = true;

        else if (item->first == "SW_Supply_Error") this->error.SW_Supply_Error = true;

        else if (item->first == "SW_Memory_Error") this->error.SW_Memory_Error = true;
    }
}

void GCUHandler::SLOT_GENERAL(uint status,
                              QString statusMessages,
                              double voltagePlus,
                              double voltageMinus ,
                              double voltageTotal ,
                              double voltageSetPoint ,
                              double voltageMax,
                              double dutyCicle ,
                              double current ,
                              double currentSetPoint ,
                              double currentMax,
                              double dutyCicleFilament,
                              double oilTemprature,
                              double mosfetTemprature,
                              QString sourceType,
                              double warmUpProgress,
                              double warmReminingTime,
                              uint error,
                              QString errorMessages
                              )
{
    //Log("SLLLLOOOOTTTT GENERAL");

    auto statusMessageMap = parseMessage(statusMessages.toStdString());
    auto errMessageMap = parseMessage(errorMessages.toStdString());

    fillStatus(parseMessage(statusMessages.toStdString()));
    fillError(parseMessage(errorMessages.toStdString()));

    //Log("status Slot::" + statusMessages.toStdString());
    //Log("error Slot::" + errorMessages.toStdString());

    bool doorOpen = false;
    // check the errors and emit signalError if one or more errors exist
    if (this -> sourceType == "AMF") {
        if(errMessageMap.size() != 0)
        {
            QString err = "";

            if  (this->error.SW_Interlock_Open)
            {
                doorOpen =  true;
            }
            else
            {
                doorOpen = false;
            }

            emit signalError(err);
        }

        if(this->doorMode == DoorMode::Close && doorOpen)
        {
            this->doorMode = DoorMode::Open;

            emit signalDoorOpen();
        }

        if (this->doorMode == DoorMode::Open && !doorOpen)
        {
            this->doorMode = DoorMode::Close;

            emit signalDoorClose();
        }
    }

    bool isXRayOn = false;

    // check the status and emit signalStatus if one or more status exist
    if(statusMessageMap.size() != 0)
    {
        QString msgs = "";
        if (this->status.SW_XRay)
        {
            isXRayOn = true;
            msgs += QString("SW_XRay")+ "\n";
        }

        //Log("gcu status messages:" + msgs.toStdString());

        emit signalStatus(msgs);
    }

    if(this->Mode == GeneratorMode::Off && isXRayOn)
    {
        // update the state of generator
        this->Mode = GeneratorMode::On;

        // start timer to handle maximum time of using x ray
        resetCounters();
        qTimer.start();

        emit signalXRayOn();
    }
    if(this->Mode == GeneratorMode::On && !isXRayOn)
    {
        // update the state of generator
        this->Mode = GeneratorMode::Off;

        /* stop timer and reset counters if we are allowed to use x ray
         * because if `AllowedTurnOn` is false, we have already stopped timer and resetted counters*/
        if(AllowedTurnOn == true)
        {
            qTimer.stop();
            resetCounters();
        }
        emit signalXRayOff();
    }

     // emit signal to update oil(generator) temprature
    emit signalUpdateTemprature(oilTemprature);


    this -> sourceType = sourceType ;

    //update resource value by generator feedback
    this->Voltage = voltageSetPoint;
    if (this -> sourceType == "AMF") {
        this->Current = currentSetPoint*1000;
    } else if (this -> sourceType == "UNICOMP") {
        this-> Current = currentSetPoint;
        this -> statusUnicomp = status ;
        this -> warmUpProgress = warmUpProgress ;
        this -> warmReminingTime = warmReminingTime ;
        emit signalUpdateUnicompStatus(status , this->Voltage , this-> Current) ;
    }

}




void GCUHandler::resetCounters()
{
    CounterForbiden = 0;
    CounterAllow = 0;
}

int GCUHandler::getStatusUnicomp() const
{
    return statusUnicomp;
}

bool GCUHandler::cState()
{
    return gcuRequestHandler->cState();
}

double GCUHandler::getWarmReminingTime() const
{
    return warmReminingTime;
}

double GCUHandler::getWarmUpProgress() const
{
    return warmUpProgress;
}

QString GCUHandler::getSourceType() const
{
    return sourceType;
}

int GCUHandler::getRemainAllowing()
{
    return CounterAllow;
}

int GCUHandler::getRemainForbidden()
{
    return MAX_COUNTER_FORBIDDEN - CounterForbiden;
}

void GCUHandler::SLOT_TIMER()
{
    Log("slot timer called: ");
    Log("CounterAllowed:" + std::to_string(CounterAllow));
    Log("CounterForbidden: " + std::to_string(CounterForbiden));
    Log("AllowedTurnOn:" + (AllowedTurnOn ? std::string("true") : std::string("false")));

    /* in Allowing mode we increase `CounterAllow` until it becomes maximum
     * when it becomes to `MAX_COUNTER_ALLOW` we must stop the generator and
     * wait as long as `MAX_COUNTER_FORBIDDEN` becomes end */
    if(AllowedTurnOn)
    {
        CounterAllow++;
        if(CounterAllow >= MAX_COUNTER_ALLOW)
        {
            AllowedTurnOn = false;
            stop();
            resetCounters();
        }
        // check the progress percentage of `CounterAllow` for sending signal to alert user
        else if(CounterAllow == (int)(MAX_COUNTER_ALLOW * 75 / 100))
        {
            emit signalRemainAllow(CounterAllow);
        }
        else if(CounterAllow == (int)(MAX_COUNTER_ALLOW * 50 / 100))
        {
            emit signalRemainAllow(CounterAllow);
        }
    }
    else
    {
        CounterForbiden++;
        if(CounterForbiden >= MAX_COUNTER_FORBIDDEN)
        {
            AllowedTurnOn = true;
            resetCounters();
            qTimer.stop();
        }
        // check the progress percentage of `CounterForbiden` for sending signal to alert user
        else if(CounterForbiden == (int)(MAX_COUNTER_FORBIDDEN * 75 / 100))
        {
            emit signalRemainForbidden(MAX_COUNTER_FORBIDDEN - CounterForbiden);
        }
    }
}
