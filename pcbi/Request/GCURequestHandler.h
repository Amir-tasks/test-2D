#ifndef REQUEST_GCU_REQUEST_HANDLER_H
#define REQUEST_GCU_REQUEST_HANDLER_H

#include "pcbi/Request/RequestHandler.h"
#include"config.h"

class GCURequestHandler : public RequestHandler {
public:
    GCURequestHandler(const std::string &url, int port);
    GCURequestHandler(int port);

    void Log(std::string);

    bool SendStart();
    bool SendStop();

    bool SendVoltage(int voltage);
    bool SendCurrent(int current);

    bool SendLeakCheck();
    bool SendCancelLeakCheck();

    // ha
    bool SendCoolDown() ;

    bool SendWarmUp();

    bool SendFlOn();
    bool SendFlOff();
    bool SendHvOn();
    bool SendHvOff();

    bool SendMode(int mode);

    bool cState() ;

};

#endif // REQUEST_GCU_REQUEST_HANDLER_H
