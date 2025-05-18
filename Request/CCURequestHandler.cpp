#include "Request/CCURequestHandler.h"

CCURequestHandler::CCURequestHandler(const std::string &url, int port) : RequestHandler(url, port)
{

}

CCURequestHandler::CCURequestHandler(int port) : RequestHandler("http://localhost", port)
{

}


void CCURequestHandler::Log(std::string msg)
{
#if defined DEBUG_CCU || defined DEBUG
    std::cout << "ccu request handler log: " << msg << std::endl;
#endif
}

bool CCURequestHandler::SendMode(int mode){

    return CallApi("mode/"+ std::to_string(mode));
}

bool CCURequestHandler::cState(int version)
{
    if (version == 3){
        return CallApi("api/v3/cstate");
    } else {
        return CallApi("api/v2/cstate");
    }
}

bool CCURequestHandler::debugMode(int mode, int version)
{
    if (version == 3){
        return CallApi("api/v3/debug/"+std::to_string(mode));
    } else {
        return CallApi("api/v2/debug/"+std::to_string(mode));
    }
}


//door methods
bool CCURequestHandler::DoorOpen(int version)
{
    if (version == 3)
        return CallApi("api/v3/open") ;
    else
        return CallApi("api/v2/open");

}
bool CCURequestHandler::DoorClose(int version)
{
    if (version == 3)
        return CallApi("api/v3/close");
    else
        return CallApi("api/v2/close");
}

//object methods
bool CCURequestHandler::SetObjectThickness(int thVal , int version)
{
    return CallApi("object/thickness/" + std::to_string(thVal));
}

bool CCURequestHandler::InitializeAll(int version)
{
    if (version == 3)
        return CallApi("api/v3/init/ALL");
    else
        return CallApi("api/v2/init/ALL");
}

//X
bool CCURequestHandler::InitializeObjectX(int version)
{
    //if(version == 2 )
    return CallApi("api/v2/init");
    //return CallApi("object/x/init");
}


// HardStop force ccu to stop immediately
bool CCURequestHandler::HardStopObjectX(int version)
{
    return CallApi("object/x/hardstop");
}

// SoftStop instruct ccu to stop smoothly
bool CCURequestHandler::SoftStopObjectX(int version)
{
    return CallApi("object/x/softstop");
}
bool CCURequestHandler::SoftStartObjectX(bool dir , int version)
{
    return CallApi("object/x/softstart/"  + std::string(dir ? "+":"-"));
}
bool CCURequestHandler::SetPointObjectX(float NewSetPoint , int version)
{
    //floatpart should be 3 digits this is forced by ccu :) excuse me for my bad english

    if (version == 3)
    {
        return CallApi("api/v3/goto/X/"+ std::to_string(int(NewSetPoint)));
    }
    else if (version == 2){
        return CallApi("api/v2/goto/X/"+ std::to_string(int(NewSetPoint)));
    }
    return false;
}

//Y
bool CCURequestHandler::InitializeObjectY(int version)
{
    //if(version == 2 )
    return CallApi("api/v2/init");
    //return CallApi("object/y/init");
}
bool CCURequestHandler::SoftStopObjectY(int version)
{
    return CallApi("object/y/softstop");
}
bool CCURequestHandler::SoftStartObjectY(bool dir , int version)
{
    return CallApi("object/y/softstart/"  + std::string(dir ? "+":"-"));
}
bool CCURequestHandler::SetPointObjectY(float NewSetPoint , int version)
{
    //floatpart should be 3 digits this is forced by ccu :) excuse me for my bad english

    if (version == 3)
        return CallApi("api/v3/goto/Y/"+ std::to_string(int(NewSetPoint)));
    else
        return CallApi("api/v2/goto/Y/"+ std::to_string(int(NewSetPoint)));

}

//tilt generator and detector
bool CCURequestHandler::InitializeTilt(int version){
    if(version == 3)
        return CallApi("api/v3/init/S/") ;
    else
        return CallApi("tilt/init");
}
bool CCURequestHandler::HardStopTilt(int version){
    return CallApi("tilt/hardstop");
}
bool CCURequestHandler::SoftStopTilt(int version)
{
    return CallApi("tilt/softstop");
}
bool CCURequestHandler::SoftStartTilt(bool dir , int version)
{
    return CallApi("tilt/softstart/"  + std::string(dir ? "+":"-"));
}
bool CCURequestHandler::SetPointTilt(float NewSetPoint , int version)
{
    //floatpart should be 3 digits this is forced by ccu :) excuse me for my bad english
    if(version == 3)
         return CallApi("api/v3/goto/S/" + std::to_string((int)NewSetPoint));
    else {
        int temp1 = std::abs(NewSetPoint);
        int temp2 = (std::abs(NewSetPoint)*1000-temp1*1000) ;
        if(NewSetPoint < 0 )
            return CallApi("tilt/new_setpoint/-/" + std::to_string(temp1) + "/" + std::to_string(temp2));
        }
    return false;
}

//detector methods

//Z
bool CCURequestHandler::InitializeDetectorZ(int version)
{
    if(version == 3)
        return CallApi("api/v3/init/DZ/") ;
    else
        return CallApi("detector/z/init");
}
bool CCURequestHandler::HardStopDetectorZ(int version)
{
    return CallApi("detector/z/hardstop");
}
bool CCURequestHandler::SoftStopDetectorZ(int version)
{
    return CallApi("detector/z/softstop");
}
bool CCURequestHandler::SoftStartDetectorZ(bool dir , int version)
{
    return CallApi("detector/z/softstart/" + std::string(dir ? "+":"-"));
}
bool CCURequestHandler::SetPointDetectorZ(float NewSetPoint , int version)
{
    //floatpart should be 3 digits this is forced by ccu :) excuse me for my bad english
    if (version == 3)
        return CallApi("api/v3/goto/DZ/" + std::to_string((int)NewSetPoint));
    else{
        int temp1 = std::abs(NewSetPoint);
        int temp2 = (std::abs(NewSetPoint)*1000-temp1*1000) ;
        if(NewSetPoint < 0 )
            return CallApi("detector/z/new_setpoint/-/" + std::to_string(temp1) + "/" + std::to_string(temp2));
    }
}

//generator methods

//Z
bool CCURequestHandler::InitializeGeneratorZ(int version)
{
    if(version == 3)
        return CallApi("api/v3/init/SZ/") ;
    else
        return CallApi("generator/z/init");
}
bool CCURequestHandler::HardStopGeneratorZ(int version)
{
    return CallApi("generator/z/hardstop");
}
bool CCURequestHandler::SoftStopGeneratorZ(int version)
{
    return CallApi("generator/z/softstop");
}
bool CCURequestHandler::SoftStartGeneratorZ(bool dir , int version)
{
    return CallApi("generator/z/softstart/" + std::string(dir ? "+":"-"));
}
bool CCURequestHandler::SetPointGeneratorZ(float NewSetPoint , int version)
{
    //floatpart should be 3 digits this is forced by ccu :) excuse me for my bad english
    if (version == 3)
        return CallApi("api/v3/goto/Z/" + std::to_string((int)NewSetPoint));
    else{
        return CallApi("api/v2/goto/Z/" + std::to_string((int)NewSetPoint));
    }
}

bool CCURequestHandler::SetPointXY(int version=2 , int NewPointX = 0 , int NewPointY = 0)
{
    if(version == 1.5 )
        return CallApi("api/p104/v1.5/object/new_setpoint/" + std::to_string(NewPointX) + "/0/" + std::to_string(NewPointY) + "/0");
    else if(version == 2 )
        return CallApi("api/v2/gotoxy/" + std::to_string(NewPointX) + "/" + std::to_string(NewPointY));
    else if(version == 3 )
        return CallApi("api/v3/gotoxy/" + std::to_string(NewPointX) + "/" + std::to_string(NewPointY));

    return false;
}

bool CCURequestHandler::SetWD(bool value , int version)
{
    if(version == 3){
        if(value == true ){
            return CallApi("api/v3/wd/1");
        }
        else{
            return CallApi("api/v3/wd/0");
        }
    }
    else{
        if(value == true ){
            return CallApi("api/v2/wd/1");
        }
        else{
            return CallApi("api/v2/wd/0");
        }
    }

}

bool CCURequestHandler::SetRGB(bool value , int version)
{
    if(version == 3){
        if(value == true ){
            return CallApi("api/v3/xon");
        }
        else{
            return CallApi("api/v3/xoff");
        }
    }
    else {
        if(value == true ){
            return CallApi("api/v2/xon");
        }
        else{
            return CallApi("api/v2/xoff");
        }
    }
}

bool CCURequestHandler::StartXMovement(bool dir , int version)
{
    if(version == 3)
    {
        if(dir == true ){
            return CallApi("api/v3/start/X/P/1");
        }
        else{
            return CallApi("api/v3/start/X/N/1");
        }
    }
    else {
        if(dir == true ){
            return CallApi("api/v2/start/X/P/1");
        }
        else{
            return CallApi("api/v2/start/X/N/1");
        }
    }
}

bool CCURequestHandler::StopXMovement(int version)
{
    if(version == 3)
        return CallApi("api/v3/stop/X");
    else
        return CallApi("api/v2/stop/X");
}

bool CCURequestHandler::StartYMovement(bool dir , int version)
{
    if(version == 3)
    {
        if(dir == true ){
            return CallApi("api/v3/start/Y/P/1");
        }
        else{
            return CallApi("api/v3/start/Y/N/1");
        }
    }
    else {
        if(dir == true ){
            return CallApi("api/v2/start/Y/P/1");
        }
        else{
            return CallApi("api/v2/start/Y/N/1");
        }
    }
}

bool CCURequestHandler::StopYMovement(int version)
{
    if(version == 3)
        return CallApi("api/v3/stop/Y");
    else
        return CallApi("api/v2/stop/Y");
}





