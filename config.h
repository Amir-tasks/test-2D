#ifndef CONFIG_H
#define CONFIG_H

//Control Debugging
//#define DEBUG
//#define DEBUG_FILE
//#define DEBUG_CCU
//#define DEBUG_GCU
//#define DEBUG_DEVCOMM
//#define DEBUG_DETECTOR
//#define DEBUG_IPCAMERA
//#define DEBUG_MSGROUTER
//#define DEBUG_IMAGEPROCESSING
#define DEBUG_DATABASE
#define DEBUG_MODE true
#define PNAME "P103"
#define CNAME "PCBI"
#define LOGS_PATH "/var/log/amf"
#define ROOT_PROJECT PNAME "-images"
#define VERSION "2.2.8"
#define Bit_Depth 16
#if Bit_Depth == 8
    #define ORIGINAL_EXTENSION  ".bmp"
#else
    #define ORIGINAL_EXTENSION  ".tiff"
#endif
#define THUMBNAIL_EXTENSION ".jpg"

#define INIT_X 0
#define INIT_Y 0
#define TOLERANCE 20
#define CCU_Version 2

#endif // CONFIG_H
