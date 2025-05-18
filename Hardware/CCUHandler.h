#ifndef HARDWARE_CCU_HANDLER_H
#define HARDWARE_CCU_HANDLER_H

#include <QObject>
#include <QVariant>
#include <memory>
#include <string>
#include <stdlib.h>
#include <vector>
#include <cmath>
#include <map>
#include <math.h>
#include <fmt/core.h>
#include <opencv2/opencv.hpp>
#include "jsoncpp/json/json.h"
#include "Request/CCURequestHandler.h"
#include "pcbi/Database/DatabaseHandler.h"
#include "pcbi/armanclass.h"

// deprecated: WE DEFINE THESE AS PRIVATE VARIABLES IN CCUHANDLER
//#define MAX_DETECTOR_Z  600 // in millimeter
//#define MAX_GENERATOR_Z 170 // in millimeter
//ccu service api version
#define CCU_API_VERSION 2


#define MIN_OBJECT_X 0// in mm it is measured based on the black color side of right
#define MIN_OBJECT_Y   0// in mm it is measured based on the black color side of top
#define MAX_OBJECT_X   2000 // in millimeter
#define MAX_OBJECT_Y   2000// in millimeter


// the relation between number of pixel and actual size in mm
#define IMAGE_SCALE     115


// define kinds of motors
#define KIND_OBJECT_X   0
#define KIND_OBJECT_Y   1
#define KIND_DOOR       2

// define states of movements
#define STATE_INITIALLIZE       "init"
#define STATE_HOMING            "home"
#define STATE_MOVING            "move"
#define STATE_IDLE              "idle"
#define STATE_STITCH            "stitch"


class CCUHandler : public QObject {
    Q_OBJECT

public:

    // declare struct for holding state of each kinds
    struct State {
        double position = 0;
        double stitchPosition = 0;
        double initPosition = 0;
        double homePosition = 0;
        std::string movementState = STATE_IDLE;

        bool isInitiallized = false;
        bool isHomed = false;
        bool isStitchMoveDone = false;
    };

    CCUHandler();

    Q_INVOKABLE void homing();
    Q_INVOKABLE void initializeAll();
    Q_INVOKABLE bool doorOpen();
    Q_INVOKABLE bool doorClose();
    Q_INVOKABLE bool moveObjectX(int  x);
    Q_INVOKABLE bool moveObjectY(int  y);
    Q_INVOKABLE bool moveObjectXY(int  x , int  y);
    Q_INVOKABLE bool startXMovement(bool dir);
    Q_INVOKABLE bool stopXMovement();
    Q_INVOKABLE bool startYMovement(bool dir);
    Q_INVOKABLE bool stopYMovement();
    Q_INVOKABLE bool setWD(bool value);
    Q_INVOKABLE bool setRGB(bool value);
    Q_INVOKABLE bool setPoints(int P1x , int P1y ,int P2x , int P2y ,int P3x , int P3y ,int P4x , int P4y);


    Q_INVOKABLE bool isHomingDone();
    Q_INVOKABLE bool isInitiallizeDone();

    Q_INVOKABLE void resetHoming();
    Q_INVOKABLE void resetInitiallize();
    Q_INVOKABLE void resetStitchMove();
    Q_INVOKABLE float getMagnification();

    Q_INVOKABLE QVariantList getStates();

    Q_INVOKABLE float getImageScale();

    Q_INVOKABLE int getMinObjectX();
    Q_INVOKABLE int getMinObjectY();
    Q_INVOKABLE int getMaxObjectX();
    Q_INVOKABLE int getMaxObjectY();

    Q_INVOKABLE bool isDoorOpen();
    Q_INVOKABLE bool isEmergencyButtonPressed();

    Q_INVOKABLE int getObjectX();
    Q_INVOKABLE int getObjectY();

    Q_INVOKABLE bool getDebugMode() ;
    Q_INVOKABLE bool setDebugMode(bool mode) ;
    Q_INVOKABLE bool cState() ;


    /* startAutoCapture calcualte steps we need to move ccu motors and fill the tasks(width and height should be in millimeter unit)
     * we use xOffset and yOffset to find out the rectangle which is drawn in AutomaticCapturePopup
     * and calculate the number of steps in both coordinates with `object_width` and `object_height` */
    Q_INVOKABLE void startAutoCapture(int xOffset, int yOffset, int object_width, int object_height);

    // stopAutoCapture clear the `tasks` vector and stop capturing
    Q_INVOKABLE void stopAutoCapture();

    // nextTask check the `tasks` and does it
    Q_INVOKABLE void doTask();

    enum TaskType {
        Movement,
    };

    struct Task {
        TaskType type;
        int x, y;
    };

    //ha
    Q_INVOKABLE int getDetIenx() const;
    Q_INVOKABLE int getDetleny() const;
    Q_INVOKABLE float getDetectorWidth() const;
    Q_INVOKABLE float getDetectorHeight() const;
    Q_INVOKABLE int getObjectOffset() const;

    Q_INVOKABLE void setDetIenx(int newDetIenx);
    Q_INVOKABLE void setDetleny(int newDetleny);
    Q_INVOKABLE void setDetectorWidth(float newDetector_width);
    Q_INVOKABLE void setDetectorHeight(float newDetector_height);
    Q_INVOKABLE void setObjectOffset(int newObject_offset);



public slots:
    void SLOT_NEWORDER(QString type);
    void SLOT_MOVEFINISH(QString type, QString kind, QString sign, double situation);
    void SLOT_OUTRANGE(QString type, QString kind, int upperBound, int lowerBound);
    void SLOT_DOOR(QString type, bool doorToOpen, bool doorToClose, bool doorOpen, bool doorClose, bool doorNeither);
    void SLOT_BACK_DOOR(QString type, bool doorOpen);
    void SLOT_EMS(QString type, bool pressed);



signals:
    Q_SIGNAL void signalSuccessMovement(int x, int y);
    Q_SIGNAL void signalUpdateDoor(bool isDoorOpen);
    Q_SIGNAL void signalUpdateEMS(bool pressed);


    // signals for move finish
    Q_SIGNAL void signalUpdateObjectMoveX(int x);
    Q_SIGNAL void signalUpdateObjectMoveY(int y);

    Q_SIGNAL void signalUpdateMagnification(float mag);

    Q_SIGNAL void signalInitiallizeDone();
    Q_SIGNAL void signalHomingDone();

    // signals for stitch
    Q_SIGNAL void signalStitchStart(int cols,int rows);
    Q_SIGNAL void signalStitchFaildToStart();
    Q_SIGNAL void signalStitchDone();
    Q_SIGNAL void signalStitchStop();
    Q_SIGNAL void signalTaskDone(int x, int y);
    Q_SIGNAL void signalTaskFailed(QString message);

    Q_SIGNAL void signalRunTimeError(QString errortype,QString message);

private:
    std::unique_ptr<CCURequestHandler> ccuRequestHandler;
    //EMS pressed
    bool emsPressed = false;

    // declare task list to handle auto capturing with ccu
    std::vector<Task> tasks;
    bool tasksCleared;

    // Automatic positions p103
    cv::Point P1 ,P2 ,P3 ,P4;

    void Log(std::string);

    /* declare a map for holding last state of each kind of motors
     * in the map we hold last state motor based on kind(for key) */
    std::map<int, State> states;


    // when any of motors is initiallizing, we shouldn't send set point movement to motors
    bool isIntiallizing();

    // when any of motors is homing, we shouldn't send set point movement to motors
    bool isHoming();




    /* magnification handling
     * we change size of shape that detector can see on table with magnification.
     * magnification is a technique that is handled with moving detector and generator
     * so we need some functions to calculate magnification in any position of detector and generator
     */
    float Magnification = 1.0;
    // calculate the distance between generator and detector
    int calcGDD(int zm_gt, int z0_dt_tetta);
    // calculate critical magnification(when we must just move detector for more magnificaiton)
    float calcMc(int gdd, int z0_gt_tetta, int tetta, int h0);

    // minimum distance of detector to table
    int getDTByTetta(int tetta);

    // minimum distance of generator to table
    int getGTByTetta(int tetta);

    // distance between maximum z value to micro switch
    int getDHByTetta(int tetta);

    //ha :  x and y ofset for automatic capturing
    int detlenx ;
    int detleny  ;
    float detectorWidth ;
    float detectorHeight  ;
    int objectOffset ;


    int homingX ;
    int homingY ;
    int homingZ ;
    int homingS ;
    int homingT ;
    int homingSZ ;
    int homingDZ ;

};

#endif // HARDWARE_GCU_HANDLER_H
