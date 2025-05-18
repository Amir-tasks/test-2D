#ifndef REQUEST_CCU_REQUEST_HANDLER_H
#define REQUEST_CCU_REQUEST_HANDLER_H
#include"config.h"

#include "pcbi/Request/RequestHandler.h"

class CCURequestHandler : public RequestHandler {
public:
    CCURequestHandler(const std::string &url, int port);
    CCURequestHandler(int port);

    void Log(std::string);
//.....................................................version 2 and older....................................................
    bool DoorOpen(int version=2);
    bool DoorClose(int version=2);

    //object methods
    bool SetObjectThickness(int thVal , int version=2);

    //X
    bool InitializeObjectX(int version=2);

    bool InitializeAll(int version=2);

    // HardStop force ccu to stop immediately
    bool HardStopObjectX(int version=2);

    // SoftStop instruct ccu to stop smoothly
    bool SoftStopObjectX(int version=2);

    bool SoftStartObjectX(bool dir , int version=2);


    bool SetPointObjectX(float NewSetPoint , int version=2);

    //Y
    bool InitializeObjectY(int version=2);


    bool SoftStopObjectY(int version=2);

    bool SoftStartObjectY(bool dir , int version=2);


    bool SetPointObjectY(float NewSetPoint , int version=2);

    //tilt generator and detector
    bool InitializeTilt(int version=2);


    bool HardStopTilt(int version=2);

    bool SoftStopTilt(int version=2);

    bool SoftStartTilt(bool dir , int version=2);


    bool SetPointTilt(float NewSetPoint , int version=2);

    //detector methods

    //Z
    bool InitializeDetectorZ(int version=2);


    bool HardStopDetectorZ(int version=2);



    bool SoftStopDetectorZ(int version=2);


    bool SoftStartDetectorZ(bool dir , int version=2);


    bool SetPointDetectorZ(float NewSetPoint , int version=2);


    //generator methods

    //Z
    bool InitializeGeneratorZ(int version=2);

    bool HardStopGeneratorZ(int version=2);

    bool SoftStopGeneratorZ(int version=2);

    bool SoftStartGeneratorZ(bool dir , int version=2);

    bool SetPointGeneratorZ(float NewSetPoint , int version=2);

    bool SetPointXY(int version , int NewPointX, int NewPointY);

    bool StartXMovement(bool dir , int version=2);

    bool StopXMovement(int version=2);

    bool StartYMovement(bool dir , int version=2);

    bool StopYMovement(int version=2);

    bool SetWD(bool value , int version=2);
    bool SetRGB(bool value , int version=2);
    bool SendMode(int mode);

    bool cState(int version=2) ;
    bool debugMode(int mode, int version=2) ;


};

#endif // REQUEST_CCU_REQUEST_HANDLER_H
