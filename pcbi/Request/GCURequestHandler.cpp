#include "pcbi/Request/GCURequestHandler.h"


GCURequestHandler::GCURequestHandler(const std::string &url, int port) : RequestHandler(url, port)
{

}

GCURequestHandler::GCURequestHandler(int port) : RequestHandler("http://localhost", port)
{

}

void GCURequestHandler::Log(std::string msg)
{
#if defined DEBUG_GCU || defined DEBUG
    std::cout << "gcu request handler log: " << msg << std::endl;
#endif
}


bool GCURequestHandler::SendStart()
{
    return CallApi("start");
}

bool GCURequestHandler::SendStop()
{
    return CallApi("stop");
}
bool GCURequestHandler::SendMode(int mode){

    return CallApi("mode/"+ std::to_string(mode));
}

bool GCURequestHandler::cState()
{
    return CallApi("cstate");
}


bool GCURequestHandler::SendVoltage(int voltage)
{
    return CallApi("vp/" + std::to_string(voltage));
}

bool GCURequestHandler::SendCurrent(int current)
{
    return CallApi("cp/" + std::to_string(current));
}


bool GCURequestHandler::SendLeakCheck()
{
    return CallApi("leakcheck/");
}
bool GCURequestHandler::SendCancelLeakCheck()
{
    return CallApi("cancelleakcheck/");
}

bool GCURequestHandler::SendCoolDown()
{
    return CallApi("cooldwn/");
}

bool GCURequestHandler::SendWarmUp()
{
    return CallApi("warmup/");
}


bool GCURequestHandler::SendFlOn()
{
    return CallApi("flon");
}


bool GCURequestHandler::SendFlOff()
{
    return CallApi("floff");
}


bool GCURequestHandler::SendHvOn()
{
    return CallApi("hvon");
}

bool GCURequestHandler::SendHvOff()
{
    return CallApi("hvoff");
}
