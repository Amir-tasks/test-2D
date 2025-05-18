#ifndef IMAGE_PROCESSING_PROVIDER_H
#define IMAGE_PROCESSING_PROVIDER_H

#include <QObject>
#include <QImage>
#include <QQuickImageProvider>
#include <QProcess>

#include "pcbi/ImageProcessing.h"
#include "pcbi/armanclass.h"
#include "pcbi/System/File.h"
#include "pcbi/Database/DatabaseHandler.h"
#include "config.h"
#include <jsoncpp/json/json.h>


#define INDEX_NONE -1
//#define labelrows 10
//#define labelcols 10
class ImageProcessingProvider : public QObject, public QQuickImageProvider
{
    Q_OBJECT



    struct Step {
        // define opencv images that we want to process
        cv::Mat image;
        cv::Mat histo;

        // define qt images that we want to show to user
        QImage qImage;
        QImage qHisto;
    };

public:
    ImageProcessingProvider(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension);

    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize);
    static cv::Mat getbgCvHisto(uint8_t bitDepth);
    // basic operations
    Q_INVOKABLE void setContrast(int val);
    Q_INVOKABLE void setMedian(int val);
    Q_INVOKABLE void setBrightness(int val);
    Q_INVOKABLE void invert(bool val);

    Q_INVOKABLE void setSharpness(int amount, int radius);
    // Ha
    Q_INVOKABLE QString stitcher(QVariantList fileName, int projectId , int cols , int rows , int pattern /* 0 means verticaly , 1 means horizontaly */ , int padding) ;
    Q_INVOKABLE void showFoto(int projectId) ;
//    Q_INVOKABLE void setMaxCurrentIndex(int currentIndex) ;
    Q_INVOKABLE int getMaxCurrentIndex() ;
    Q_INVOKABLE void seCurrentIndex(int Index) ;
    Q_INVOKABLE int getCurrentIndex() ;
    Q_INVOKABLE void removeFishEyesDistortion() ;
    Q_INVOKABLE void setBlackSquersAxisX(int newBlackSquersAxisX);
    Q_INVOKABLE void setBlackSquersAxisY(int newBlackSquersAxisY);
    const cv::Mat &getK() const;
    const cv::Mat &getMtx() const;

    Q_INVOKABLE void setIsVoltageInFooter(bool newIsVoltageInFooter);
    Q_INVOKABLE void setIsCurrentInFooter(bool newIsCurrentInFooter);
    Q_INVOKABLE void setIsGainInFooter(bool newIsGainInFooter);
    Q_INVOKABLE void setIsLabelInFooter(bool newIsGainInFooter);
    Q_INVOKABLE void setIsExpuserInFooter(bool newIsExpuserInFooter);
    void setVoltage(int newVoltage);
    void setCurrent(int newCurrent);
    void setGain(int newGain);
    void setExpuser(int newExpuser);
    void setLabel(std::string newLabel);

    Q_INVOKABLE bool getIsCurrentInFooter() const;
    Q_INVOKABLE bool getIsLabelInFooter() const;
    Q_INVOKABLE bool getIsVoltageInFooter() const;
    Q_INVOKABLE bool getIsGainInFooter() const;
    Q_INVOKABLE bool getIsExpuserInFooter() const;
    int getVoltage() const;
    int getCurrent() const;
    int getGain() const;
    int getExpuser() const;
    std::string getLabel() const;


    Q_INVOKABLE void setLevel(int minValue, float gamma, int maxValue , int bitDepth = 16 );
    Q_INVOKABLE void setColormap(int val);
    Q_INVOKABLE void addText(QString text, int x, int y, int fontSize, QString fontColor);
    Q_INVOKABLE void addRectangle(int x, int y, int width, int height);
    Q_INVOKABLE void addCircle(int x, int y, int width, int height);
    Q_INVOKABLE void addLine(int startx, int starty, int endx, int endy);
    Q_INVOKABLE void setShowEdge(bool show);
    Q_INVOKABLE void loadImage(int projectId, QString filename);
    Q_INVOKABLE bool saveImage();

    // validating functions
    Q_INVOKABLE int getTempChannels();

    // steps function
    Q_INVOKABLE bool firstStep();
    Q_INVOKABLE bool previousStep();
    Q_INVOKABLE bool nextStep();
    Q_INVOKABLE void addStep();
    Q_INVOKABLE void clearSteps();

public slots:
    void slotUpdateImage(const QImage &,const QImage &);
    void footerImageSlot(const QString &dsetinationFilePath, const  QString& srcFile , const  int& voltage , const  int& current , const  int& gain ,
                         const  int& exposerTime , const QString& label ,const QVariantList &serials) ;

signals:
    // a  signal that we emit when an image processed
    Q_SIGNAL void signalProcessImage();
    // a signal that we emit when user change the step
    Q_SIGNAL void signalUpdateStep();

    //ha : a signal that emit when we have problem in remove fish eyes distortion
    Q_SIGNAL void signalFaltRemoveFishEyesDistortion() ;
    //ha : a signal that emit when remove fish eyes distortion  is done
    Q_SIGNAL void signalDoneRemoveFishEyesDistortion(double fx,double c1r2,double cx,double c2r1,double fy,double cy,double c3r1,double c3r2,double c3r3 , double k1,double k2,double k3,double p1) ;
    void runtimeError(QString errortype,QString message);

private:

    File fileHelper;


    // define opencv images that we want to process
    cv::Mat bgCvHisto;

    // hold the details of image in these variables
    int ProjectId = 0;
    QString Filename = "";

    // hold the steps of changing image
    std::vector<Step> steps;
    Step currentStep;
    int currentStepIndex = INDEX_NONE;

    // declate tempStep to store temporary image that processed
    Step tempStep;

    bool ShowEdge = false;
    bool ShowInvert = false;


    void Log(std::string s);
    void updateQtImages();

    int maxCurrentIndex ;
    int currentIndex ;
    bool isLabelInFooter = true ;
    bool isVoltageInFooter = true ;
    bool isCurrentInFooter = true ;
    bool isGainInFooter = true ;
    bool isExpuserInFooter = true ;
    int voltage ;
    int current ;
    int gain ;
    std::string label ;
    int expuser ;

    std::string rootProjectPath = (QString(std::getenv("HOME")+QString("/")+QString(ROOT_PROJECT)+QString("/"))).toStdString();

    //ha : declare parameter for remove fish eyes distortion .
    int blackSquersAxisX ;
    int blackSquersAxisY ;
    cv::Mat mtx = cv::Mat::zeros(3, 3, CV_64F);
    cv::Mat k = cv::Mat::zeros(4, 1, CV_64F);

    int bitDepth ;
};


#endif // IMAGE_PROCESSING_PROVIDER_H
