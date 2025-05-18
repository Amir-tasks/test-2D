#ifndef IMAGEPROCESSING_H
#define IMAGEPROCESSING_H

#include <iostream>
#include <cstdio>
#include <array>
#include <opencv2/highgui.hpp>
#include <opencv2/imgcodecs.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/opencv.hpp>
#include <opencv2/stitching.hpp>
#include <fmt/core.h>
#define labelrows 10
#define labelcols 10
namespace imageprocessing
{

void add_footer(const cv::Mat &input_frame, cv::Mat &output_frame,
        const int fontSize, const std::string &fontColor,
        const int voltage, const int current, const int gain,
        const int exposure_time, const std::string &label,
        const std::string &date,
        const std::string serials[labelrows][labelcols]);

void calculate_histogram(const cv::Mat &bgHisto, const cv::Mat &src,
             cv::Mat &dst, const uint8_t bit_depth, char color = 0);

void adjust_text(cv::Mat &input, cv::Mat &output, const std::string &text,
         int x, int y, int size, const std::string &color);

void draw_circle(const cv::Mat &input_frame, cv::Mat &output_frame, int x,
         int y, int width, int height);

void draw_rectangle(const cv::Mat &input_frame, cv::Mat &output_frame, int x,
            int y, int width, int height);

void draw_line(const cv::Mat &input_frame, cv::Mat &output_frame, int startx,
           int starty, int endx, int endy);

void show_edge(const cv::Mat &input_frame, cv::Mat &output_frame,
           const uint8_t method = 1, const double threshold1 = 20,
           const double threshold2 = 20, const int apertureSize = 3,
           const bool L2gradient = false);

void add_edge(const cv::Mat &input_frame, cv::Mat &output_frame,
          const uint8_t method = 1, const double threshold1 = 20,
          const double threshold2 = 20, const int apertureSize = 3,
          const bool L2gradient = false);

void adjust_brightness(const cv::Mat &input_frame, cv::Mat &output_frame,
               const int brightness = 0, const uint8_t bit_depth = 8);

void adjust_contrast(const cv::Mat &input_frame, cv::Mat &output_frame,
             const double contrast = 1.0);

void adjust_colormap(const cv::Mat &input_frame, cv::Mat &output_frame,
             const uint8_t colormap_id);

void adjust_level(const cv::Mat &input_frame, cv::Mat &output_frame,
          const int min_thr = 0, const int max_thr = 65535,
          const float gamma = 1.0, const bool gamma_correction = true,
          uint8_t bit_depth = 16);

void adjust_image_by_kernel(
    const cv::Mat &input_frame, cv::Mat &output_frame,
    const int kernel_id = 1,
    const cv::Mat &custom_kernel = (cv::Mat_<double>(3, 3) << 0, -1, 0, -1,
                    5, -1, 0, -1, 0),
    const bool use_custom_kernel = false);


void average_of_images(std::string path , int count , cv::Mat &output_frame) ;

void normalize_and_integrate_single_image(cv::Mat &input_frame,
                      cv::Mat &output_frame,
                      cv::Mat &gain_frame,
                      cv::Mat &offset_frame,
                      const uint8_t filter_size = 5,
                      const uint8_t bit_depth = 16);

void remove_distortion(
    cv::Mat &input_frame, cv::Mat &output_frame,
    const cv::Mat &K = (cv::Mat_<double>(3, 3) << 7641.7, 0.0, 1840.48, 0.0,
                7632.2, 1196.6, 0.0, 0.0, 1.0),
    const cv::Mat &distortionCoef = (cv::Mat_<double>(1, 5) << -0.5998,
                     0.8884, 0.0237, 0.0170, 7.1839),
    const int method = 1);

void remove_border(const cv::Mat &input_frame, cv::Mat &output_frame,
           const cv::Rect &crop_region);

void adjust_sharpenning(const cv::Mat &input_frame, cv::Mat &output_frame,
            float amount, float radius);

void warp_perspective(const cv::Mat &input_frame, cv::Mat &output_frame,
              const std::vector<cv::Point2f> &roi_corners);

// Note: there is a typo in function name
void wrap_perspective(const cv::Mat &input_frame, cv::Mat &output_frame,
              const std::vector<cv::Point2f> &roi_corners);

void Invert(const cv::Mat &input_frame, cv::Mat &output_frame);

void Stitch(std::vector<std::string> &input_frame_path, cv::Mat &output_frame,
        const int cols, const int rows, const int pattern = 0,
        const int padding = 50);
void remove_fisheyes_distortion(std::string input_frames_path,
                const int blackSquersAxisX,
                const int blackSquersAxisY, cv::Mat &mtx,
                cv::Mat &k);

template <typename Vec4T, typename T>
void put_image(cv::Mat &overlay, cv::Mat &background, int x, int y)
{
    for (int i = 0; i < overlay.rows; ++i) {
        for (int j = 0; j < overlay.cols; ++j) {
            Vec4T overlayPixel = overlay.at<Vec4T>(i, j);
            if (overlayPixel[3] == 0)
                continue;

            Vec4T &backgroundPixel =
                background.at<Vec4T>(y + i, x + j);

            float alpha = overlayPixel[3] /
                      static_cast<float>(
                          std::numeric_limits<T>::max());

            for (int channel = 0; channel < 3; ++channel) {
                backgroundPixel[channel] = cv::saturate_cast<T>(
                    overlayPixel[channel] * alpha +
                    backgroundPixel[channel] * (1 - alpha));
            }

            backgroundPixel[3] = std::numeric_limits<T>::max();
        }
    }
}

} // namespace imageprocessing
#endif
