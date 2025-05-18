#include "pcbi/Threads/IPCameraThread.h"

#define X_COEF_CROP 1.199 //3845/3206
#define Y_COEF_CROP 1.307 //2831/2166
#define  PERSPECTIVE_COEF 900

void IPCameraThread::Log(std::string s)
{
#if defined DEBUG_IPCAMERA || defined DEBUG
    std::cout << "Visible camera:  " << s.c_str() << std::endl;
#endif
}

IPCameraThread::IPCameraThread(const std::string &uri) : Uri(uri)
{
    this->cap = cv::VideoCapture(Uri.c_str(), cv::CAP_FFMPEG);
}

void IPCameraThread::run()
{
    while (true) {
        try
        {
            usleep(1000000);
            //mx.lock();
            if(cameraMode == CameraMode::Stopped)
            {
                cap.release();
                continue;
            }

            cap.open(Uri.c_str(), cv::CAP_FFMPEG);

            if (!cap.isOpened()) {
                Log("Cannot open RTSP stream");
                //mx.unlock();
                continue;
            }
            //mx.unlock();
            while (true) {
                mx.lock();
                cap >> this->cvImage;

                if(cameraMode != CameraMode::Started)
                {
                    mx.unlock();
                    break;
                }
                QImage qimage((const uchar*)this->cvImage.data, this->cvImage.cols, this->cvImage.rows, this->cvImage.step, QImage::Format::Format_BGR888);
                emit signalResultBody(qimage);
                mx.unlock();
                usleep(1000);
            }

            cap.release();

        }
        catch (std::exception &ex)
        {
            std::cout << "Generic exception from std :" << std::endl;
            std::cout << ex.what() << std::endl;
        }

        mx.unlock();
    }
}

void IPCameraThread::startCamera()
{
    if(cameraMode != CameraMode::Stopped)
        return;

    try {

        mx.lock();

        cameraMode = CameraMode::Started;

        Log("visible camera started");

    }
    catch (std::exception &ex)
    {
        Log("Generic exception from std in start camera:" + std::string(ex.what()));
    }
    mx.unlock();
}


void IPCameraThread::stopCamera()
{
    if(cameraMode != CameraMode::Started)
        return;

    try {

        mx.lock();

        cameraMode = CameraMode::Stopped;

        Log("visible camera stoped");
    }
    catch (std::exception &ex)
    {
        Log("Generic exception from std in stop camera:" + std::string(ex.what()));
    }
    mx.unlock();
}

void IPCameraThread::captureTable()
{
    if(cameraMode != CameraMode::Started)
    {
        this->cvTableImage = getBlackImage();
        return;
    }

    try {

        mx.lock();
	//geting data from database . 
        DatabaseHandler *databaseHandler = new DatabaseHandler();
        setMTXBySphericalmatVisibleCalibrationStruct(databaseHandler->getSphericalmatVisibleCalibrationRAW(1)) ;
        setKByDistortionCoefVisibleCalibrationStruct(databaseHandler->getDistortioncoefvisibleCalibrationRAW(1)) ;
        setCropRegionByCropRegionVisibleCalibrationStruct(databaseHandler->getCropregionVisibleCalibrationRAW(1)) ;


        cv::Mat_<double> mtx = this ->mtx ;
        cv::Mat_<double> K = this ->k ;

        imageprocessing::remove_distortion(this->cvImage, this->cvUnDistoredImage , mtx , K);



        calculateYCoefDistortion() ;
        calculateXCoefDistortion() ;
        std::vector<cv::Point2f> roi_corners;
        setRoiRegionByPerspectiveVisibleCalibrationStruct(databaseHandler->getPerspectiveVisibleCalibrationRAW(1)) ;

        imageprocessing::wrap_perspective(this->cvUnDistoredImage, this->cvTableImage,this ->roi_corners);
//        if(this->rotation!=-1) cv::rotate(this->cvTableImage,this->cvTableImage,this->rotation);
        cv::rotate(this->cvTableImage,this->cvTableImage,0);
//        if(this->flipcode>=-1 && this->flipcode<=1)
//           cv::flip(this->cvTableImage, this->cvTableImage,this->flipcode);
        cv::flip(this->cvTableImage, this->cvTableImage,1);
//        cv::flip(this->cvTableImage, this->cvTableImage,0);
        delete databaseHandler;
    }
    catch (std::exception &ex)
    {
        Log("Generic exception from std in captureTable: " + std::string(ex.what()));
    }

    mx.unlock();
}

IPCameraThread::CameraMode IPCameraThread::getCameraMode()
{
    return cameraMode;
}

cv::Mat IPCameraThread::getTableImage()
{
    return this->cvTableImage;
}

cv::Mat IPCameraThread::getUnDistoredImagesImage()
{
    return this -> cvUnDistoredImage;
}

const cv::Mat &IPCameraThread::getCvImage() const
{
    return cvImage;
}

bool IPCameraThread::setUri(std::string uri)
{
    stopCamera();
    mx.lock();
    this->cap.release();

    this->cap.open(uri.c_str(), cv::CAP_FFMPEG);

    if (!cap.isOpened())
    {
        mx.unlock();
        return false;
    }
    else
    {
        this->cap.release();
        this->cap.~VideoCapture();
        this->Uri = uri ;
        this->cap = cv::VideoCapture(Uri.c_str(), cv::CAP_FFMPEG);

    }
    mx.unlock();
    return true;

}

void IPCameraThread::setMTXBySphericalmatVisibleCalibrationStruct(std::shared_ptr<SphericalmatVisibleCalibration> spherMatVisCal)
{
    cv::Mat_<float> mtx(3,3);
    mtx[0][0] = spherMatVisCal->Fx ; mtx[0][1] = spherMatVisCal->C1R2 ;mtx[0][2] = spherMatVisCal->Cx ;
    mtx[1][0] = spherMatVisCal->C2R1 ;mtx[1][1] = spherMatVisCal->Fy   ;mtx[1][2] = spherMatVisCal->Cy ;
    mtx[2][0] = spherMatVisCal->C3R1 ;mtx[2][1] = spherMatVisCal->C3R2 ;mtx[2][2] = spherMatVisCal->C3R3 ;
    this-> mtx = mtx;
}

void IPCameraThread::setKByDistortionCoefVisibleCalibrationStruct(std::shared_ptr<DistortionCoefVisibleCalibration> distCoefVisCal)
{
    cv::Mat_<float> k(1,4);
    k[0][0] = distCoefVisCal->K1 ; k[0][1] = distCoefVisCal->K2 ; k[0][2] = distCoefVisCal->K3 ; k[0][3] = distCoefVisCal->P1 ;
    this -> k = k ;
}

void IPCameraThread::setRoiRegionByPerspectiveVisibleCalibrationStruct(std::shared_ptr<PerspectiveVisibleCalibration> presVisCal)
{
    std::vector<cv::Point2f> roi_corners;

    roi_corners.push_back(cv::Point2f((float)(this -> xCoefDistortion*(presVisCal->TopLeftX)), (float)(this -> yCoefDistortion*(presVisCal->TopLeftY))));//TL
    roi_corners.push_back(cv::Point2f((float)(this -> xCoefDistortion*(presVisCal->TopRightX)), (float)(this -> yCoefDistortion*(presVisCal->TopRightY))));//TR
    roi_corners.push_back(cv::Point2f((float)(this -> xCoefDistortion*(presVisCal->BottomRightX)), (float)(this -> yCoefDistortion*(presVisCal->BottomRightY))));//BR
    roi_corners.push_back(cv::Point2f((float)(this -> xCoefDistortion*(presVisCal->BottomLeftX)), (float)(this -> yCoefDistortion*(presVisCal->BottomLeftY))));//BL


    this ->roi_corners = roi_corners ;
}

void IPCameraThread::setCropRegionByCropRegionVisibleCalibrationStruct(std::shared_ptr<CropRegionVisibleCalibration> crpRegVisCal)
{
    // X_COEF_CROP and Y_COEF_CROP are wronge .
    this->topLeft = cv::Point((int)(X_COEF_CROP*(crpRegVisCal->TopLeftX)),(int)(Y_COEF_CROP*(crpRegVisCal->TopLeftY)));
    this->bottomRight = cv::Point((int)(X_COEF_CROP*(crpRegVisCal->BottomRightX)),(int)(Y_COEF_CROP*(crpRegVisCal->BottomRightY)));
}

void IPCameraThread::setflipcode(int flipcode)
{
    this->flipcode=flipcode;
}

void IPCameraThread::setRotation(int rotation)
{
    this->rotation=rotation;
}

int IPCameraThread::getRotation()
{
    return this->rotation ;
}

cv::Mat IPCameraThread::getBlackImage()
{
    cv::Mat m = cv::Mat::ones(10, 10, CV_8UC3);
    return m;
}

void IPCameraThread::calculateYCoefDistortion()
{
    float row = this -> cvUnDistoredImage.rows ;
    this ->yCoefDistortion = (float)(row/PERSPECTIVE_COEF);
}

const cv::Mat &IPCameraThread::getCvTableImage() const
{
    return cvTableImage;
}

void IPCameraThread::calculateXCoefDistortion()
{
    float col = this -> cvUnDistoredImage.cols ;
    this ->xCoefDistortion = (float)(col/PERSPECTIVE_COEF);
}
