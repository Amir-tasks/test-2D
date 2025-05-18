#ifndef HARDWARE_GCU_HANDLER_H
#define HARDWARE_GCU_HANDLER_H

#include <QObject>
#include <QMap>
#include <QTimer>
#include<QVariant>
#include <memory>
#include <string>
#include <stdlib.h>
#include <fmt/core.h>
#include <jsoncpp/json/json.h>
#include "pcbi/Request/GCURequestHandler.h"
#include "pcbi/Core/QKeyValue.h"


#define MAX_COUNTER_ALLOW        900 // 60 * 15    (15 minutes)
#define MAX_COUNTER_FORBIDDEN    300 // 60 * 5     (5 minutes)

// don't change the value of enums, because we use these in qml code
enum GeneratorMode {
    Off = 0,
    On = 1
};

enum DoorMode {
    Open = 0,
    Close = 1
};

// define the gcu status structure to hold the status message recieved from the feedback
struct GCUStatus {
    bool SW_Flmnt_ON_Lgal = false;
    bool SW_Flmnt_ON = false;
    bool SW_Flmnt_StndBy = false;
    bool SW_HV_ON_Lgal = false;
    bool SW_HV_ON = false;
    bool SW_XRay = false;
    bool SW_HV_Reg_OK = false;
    bool SW_CR_Reg_OK = false;
    bool SW_eeprom_erase = false;
    bool SW_Audio_Alarm = false;
    bool SW_Mos_Fan_ON = false;
    bool SW_Tube_Fan_ON = false;
    bool SW_WiFi_ON = false;
    bool SW_LeakCheck = false;
    bool SW_Warmup = false;
};

// define the gcu error structure to hold the error message recieved from the feedback
struct GCUError {
    bool SW_Interlock_Open = false;
    bool SW_Interlock_Opened = false;
    bool SW_Seasoning_ND = false;
    bool SW_Maintanance = false;
    bool SW_Tube_Leakage = false;
    bool SW_CR_Fdback_Err = false;
    bool SW_HV_Fdback_Err = false;
    bool SW_Commnication = false;
    bool SW_CR_CrtclOvr = false;
    bool SW_CR_Overshoot = false;
    bool SW_HV_CrtclOvr = false;
    bool SW_HV_Overshoot = false;
    bool SW_CrtclAsymtry = false;
    bool SW_Asymmetry = false;
    bool SW_Tube_Temp = false;
    bool SW_Mos_Temp = false;
    bool SW_Tube_Connect = false;
    bool SW_Arcing = false;
    bool SW_AC_Error = false;
    bool SW_Supply_Error = false;
    bool SW_Memory_Error = false;
};

class GCUHandler : public QObject {
    Q_OBJECT

public:
    GCUHandler();

    Q_INVOKABLE bool start();
    Q_INVOKABLE bool stop();

    // leak check api
    Q_INVOKABLE bool leakCheck();
    Q_INVOKABLE bool cancelLeakCheck();

    // ha : cool down
    Q_INVOKABLE bool coolDown();

    // warm up
    Q_INVOKABLE bool warmUp();

    // setter functions
    Q_INVOKABLE bool setVoltage(int vol);
    Q_INVOKABLE bool setCurrent(int curr);
    Q_INVOKABLE bool setLoggingMode(int mode);

    // getter functions
    Q_INVOKABLE int getVoltage();
    Q_INVOKABLE int getCurrent();
    Q_INVOKABLE int getMode();

    // status and error structure getter
    Q_INVOKABLE QVariant getStatus();
    Q_INVOKABLE QVariant getError();

    Q_INVOKABLE bool isDoorOpen();

    // handle maximum time of using x ray
    Q_INVOKABLE bool isAllowedTurnOn();
    Q_INVOKABLE int getRemainAllowing();
    Q_INVOKABLE int getRemainForbidden();

    // ha unicomp
    Q_INVOKABLE QString getSourceType() const;
    Q_INVOKABLE double getWarmUpProgress() const;
    Q_INVOKABLE double getWarmReminingTime() const;
    Q_INVOKABLE int getStatusUnicomp() const;

    Q_INVOKABLE bool cState() ;


public slots:
    void SLOT_GENERAL(uint, QString, double, double, double, double, double, double, double, double, double, double, double, double, QString, double, double, uint, QString);

    // slot for timer
    void SLOT_TIMER();

signals:
    Q_SIGNAL void signalUpdateUnicompStatus(int,int,int);

    Q_SIGNAL void signalUpdateTemprature(double);
    Q_SIGNAL void signalError(QString);
    Q_SIGNAL void signalStatus(QString);

    Q_SIGNAL void signalXRayOn();
    Q_SIGNAL void signalXRayOff();

    Q_SIGNAL void signalDoorOpen();
    Q_SIGNAL void signalDoorClose();

    Q_SIGNAL void signalTempretureHigh();

    // signals for alerting max using x ray and notify remaining time that we can use xray
    Q_SIGNAL void signalRemainAllow(int);
    Q_SIGNAL void signalRemainForbidden(int);
    Q_SIGNAL void signalMaxTimeUsed();


private:
    std::unique_ptr<GCURequestHandler> gcuRequestHandler;

    void Log(std::string);


    // hold the states with these variables
    volatile int Voltage = 60;
    volatile int Current = 100;
    volatile GeneratorMode Mode = GeneratorMode::Off;
    volatile DoorMode doorMode = DoorMode::Close;


    // parse recieved messages from `SLOT_GENERAL` and return a key value map
    std::map<std::string, std::string> parseMessage(const std::string &msg);
    void fillStatus(const std::map<std::string, std::string> &values);
    void fillError(const std::map<std::string, std::string> &values);

    // define status and error to hold the feedback results
    GCUStatus status;
    GCUError error;

    /* define counter and timer to handle
    * maxmimum time of using generator when its on */
    bool AllowedTurnOn = true;
    int CounterAllow = 0;
    int CounterForbiden = 0;
    QTimer qTimer;
    void resetCounters();

    //UNICOMP
    QString sourceType ;
    double warmUpProgress ;
    double warmReminingTime ;
    int statusUnicomp ;



};

#endif // HARDWARE_GCU_HANDLER_H
