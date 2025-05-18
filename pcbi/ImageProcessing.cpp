#include "ImageProcessing.h"

#include <iostream>

void imageprocessing::add_footer(
        const cv::Mat &input_frame, cv::Mat &output_frame, const int fontSize,
        const std::string &fontColor, const int voltage, const int current,
        const int gain, const int exposure_time, const std::string &label,
        const std::string &date,
        const std::string serials[labelrows][labelcols])
{

#define FOOTER_FIRST_TEXT_ROW 10
#define FOOTER_FIRST_TEXT_COLUMN 30
#define FOOTER_ROWS_ON_INPUT_FRAME_ROWS_RATIO 0.09
#define FOOTER_TEXT_FONT_TICKNESS 2
#define FOOTER_TEXT_SIZE  1.5
#define FOOTER_TEXT_COLS_DISTANCE  50
#define FOOTER_LABEL_COLUMN 5
#define FOOTER_LABEL_ROWS_DISTANCE 30

    int Row = 1 , Col = 1 ;
    for (int i = 0; i < labelrows; i++)
        for (int j = 0; j < labelcols; j++) {
            if (serials[i][j] != "") {
                Row = i + 1 ;
                Col = j + 1 ;
            }
        }

    // in case of empty element in last row or col .
    Row++ ;
    Col++ ;

    int FOOTER_LABEL_COLS_DISTANCE = 220 ;
    double FOOTER_TEXT_LABLE_SIZE = 0.8;

    if (Row == 10) {
        FOOTER_TEXT_LABLE_SIZE = 0.8;
        FOOTER_LABEL_COLS_DISTANCE = 260 ;
    } else if (Row == 9) {
        FOOTER_TEXT_LABLE_SIZE = 0.8;
        FOOTER_LABEL_COLS_DISTANCE = 260 ;
    } else if (Row == 8) {
        FOOTER_TEXT_LABLE_SIZE = 0.9;
        FOOTER_LABEL_COLS_DISTANCE = 280 ;
    } else if (Row == 7) {
        FOOTER_TEXT_LABLE_SIZE = 0.9;
        FOOTER_LABEL_COLS_DISTANCE = 280 ;
    } else if (Row == 6) {
        FOOTER_TEXT_LABLE_SIZE = 1.0;
        FOOTER_LABEL_COLS_DISTANCE = 300 ;
    } else if (Row == 5) {
        FOOTER_TEXT_LABLE_SIZE = 1.0;
        FOOTER_LABEL_COLS_DISTANCE = 300 ;
    } else if (Row == 4) {
        FOOTER_TEXT_LABLE_SIZE = 1.1;
        FOOTER_LABEL_COLS_DISTANCE = 320 ;
    } else if (Row == 3) {
        FOOTER_TEXT_LABLE_SIZE = 1.1;
        FOOTER_LABEL_COLS_DISTANCE = 320 ;
    } else if (Row == 2) {
        FOOTER_TEXT_LABLE_SIZE = 1.2;
        FOOTER_LABEL_COLS_DISTANCE = 340 ;
    } else if (Row == 1) {
        FOOTER_TEXT_LABLE_SIZE = 1.2;
        FOOTER_LABEL_COLS_DISTANCE = 340 ;
    }

    input_frame.copyTo(output_frame);

    cv::Point p(FOOTER_FIRST_TEXT_ROW, FOOTER_FIRST_TEXT_COLUMN);
    cv::Point plabel(FOOTER_FIRST_TEXT_ROW, FOOTER_LABEL_COLUMN);

    // adjust color
    cv::Scalar footer_text_color(0, 0, 0), footer_bg_color(255, 255, 255);
    if (fontColor == "#ffffff") {
        footer_bg_color = cv::Scalar(0, 0, 0);
        footer_text_color = cv::Scalar(255, 255, 255);
    }

    std::string line1 = "Date: " + date;
    std::string line2 = "Source: (voltage=" + std::to_string(voltage) + "KV)";
    std::string line3 = "Source: (current=" + std::to_string(current) + "uA)";
    std::string line4 = "Detector: (gain=" + std::to_string(gain) + ")";
    std::string line5 = "Detector: (exposure time=" + std::to_string(exposure_time / 1000) + "ms)";
    std::string line6 = "Label: " + label;

    std::vector<std::string> footer_text = { line1 , line2 , line3 , line4 , line5 , line6 };

    int footer_row = p.y + 6 * FOOTER_TEXT_COLS_DISTANCE + FOOTER_FIRST_TEXT_ROW ;


    cv::Size footer_size(input_frame.cols*2.5/5 , footer_row);
    cv::Mat footer(footer_size,((input_frame.channels() == 1) ?
                                    ((input_frame.depth() == 2) ? CV_16UC1 : CV_8UC1) :
                                    ((input_frame.depth() == 2) ? CV_16UC3 : CV_8UC3)) , footer_bg_color);

    cv::Size footer_size_lable(Col*FOOTER_LABEL_COLS_DISTANCE , Row*FOOTER_LABEL_ROWS_DISTANCE+10);
    cv::Mat footer_lable(footer_size_lable,((input_frame.channels() == 1) ?
                                                ((input_frame.depth() == 2) ? CV_16UC1 : CV_8UC1) :
                                                ((input_frame.depth() == 2) ? CV_16UC3 : CV_8UC3)) , footer_bg_color);

    cv::Mat temp_footer(cv::Size(input_frame.cols , footer_row) , (input_frame.channels() == 1) ?
                           ((input_frame.depth() == 2) ? CV_16UC1 : CV_8UC1) :
                           ((input_frame.depth() == 2) ? CV_16UC3 : CV_8UC3)  , footer_bg_color);

    cv::Mat total_footer(cv::Size(input_frame.cols , footer_row) , (input_frame.channels() == 1) ?
                             ((input_frame.depth() == 2) ? CV_16UC1 : CV_8UC1) :
                             ((input_frame.depth() == 2) ? CV_16UC3 : CV_8UC3) , footer_bg_color);


    int row = 0;
    cv::putText(footer, footer_text[0],
            p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
            cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
            footer_text_color, FOOTER_TEXT_FONT_TICKNESS);
    row++;

    if (voltage != 0) {
        cv::putText(footer, footer_text[1],
                p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
                cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
                footer_text_color, FOOTER_TEXT_FONT_TICKNESS);
        row++;
    }

    if (current != 0) {
        cv::putText(footer, footer_text[2],
                p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
                cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
                footer_text_color, FOOTER_TEXT_FONT_TICKNESS);
        row++;
    }

    if (gain != 0) {
        cv::putText(footer, footer_text[3],
                p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
                cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
                footer_text_color, FOOTER_TEXT_FONT_TICKNESS);
        row++;
    }

    if (exposure_time != 0) {
        cv::putText(footer, footer_text[4],
                p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
                cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
                footer_text_color, FOOTER_TEXT_FONT_TICKNESS);
        row++;
    }

    if (label != "") {
        cv::putText(footer, footer_text[5],
                p + cv::Point(5, p.y + row * FOOTER_TEXT_COLS_DISTANCE),
                cv::FONT_HERSHEY_SIMPLEX, FOOTER_TEXT_SIZE,
                footer_text_color, FOOTER_TEXT_FONT_TICKNESS);

        for (int i = 0; i < labelrows; i++)
            for (int j = 0; j < labelcols; j++) {
                std::string footertext = (serials[i][j] == "") ?"     " :label + serials[i][j];
                cv::putText(footer_lable, footertext,
                            p + cv::Point(
                                FOOTER_LABEL_COLUMN +
                                FOOTER_LABEL_COLS_DISTANCE * j ,
                                i * FOOTER_LABEL_ROWS_DISTANCE),
                            cv::FONT_HERSHEY_SIMPLEX,
                            FOOTER_TEXT_LABLE_SIZE, footer_text_color,
                            FOOTER_TEXT_FONT_TICKNESS);
            }
    }

    cv::copyMakeBorder(footer_lable, footer_lable, 0, 100, 0, 50, cv::BORDER_CONSTANT, cv::Scalar(0, 0, 0)) ;
    cv::resize(footer_lable , footer_lable , cv::Size(input_frame.cols*2.5/5 , footer_row)) ;
    cv::Mat imgs_for_hconcat[] = { footer , footer_lable };
    cv::hconcat(imgs_for_hconcat, 2, temp_footer);


    if (input_frame.depth() == 2) {
        for (int i = 0; i < temp_footer.rows; i++) {
            for (int j = 0; j < temp_footer.cols; j++) {
                if (temp_footer.at<uint16_t>(i, j) == 255) {
                    total_footer.at<uint16_t>(i, j) = 65535 ;
                }
            }
        }
    } else if (input_frame.depth() == 0) {
        for (int i = 0; i < temp_footer.rows; i++) {
            for (int j = 0; j < temp_footer.cols; j++) {
                total_footer.at<uint8_t>(i, j) = temp_footer.at<uint8_t>(i, j);
            }
        }
    }

    cv::Mat imgs_for_vconcat[] = { input_frame, total_footer };
    cv::vconcat(imgs_for_vconcat, 2, output_frame);
}

std::string execute_command(const std::string &command)
{
    std::string result;
    std::array<char, 128> buffer;

    auto pipe = popen(command.c_str(), "r");
    if (!pipe) {
        std::cerr << "popen() failed" << std::endl;
        return "";
    }

    while (fgets(buffer.data(), buffer.size(), pipe) != nullptr) {
        result += buffer.data();
    }

    auto returnCode = pclose(pipe);
    if (returnCode != 0) {
        return "";
    }

    result.erase(result.find_last_not_of(" \n\r\t") + 1);

    return result;
}

void imageprocessing::adjust_text(cv::Mat &input, cv::Mat &output,
                                  const std::string &text, int x, int y,
                                  int size, const std::string &color)
{
    std::string command =
            fmt::format("/usr/bin/textimg.py '{}' --size {} --color '{}'",
                        text, size, color);

    cv::Mat overlay =
            cv::imread(execute_command(command), cv::IMREAD_UNCHANGED);

    if (overlay.empty()) {
        std::cerr << "Failed to load overlay image" << std::endl;
        return;
    }

    if (overlay.channels() != 4) {
        std::cerr << "overlay image must have 4 channels (RGBA)"
                  << std::endl;
        return;
    }

    cv::Mat outputBGRA;

    if (input.channels() == 1) {
        cv::cvtColor(input, outputBGRA, cv::COLOR_GRAY2BGRA);
    }

    else {
        outputBGRA = input.clone();
        cv::cvtColor(outputBGRA, outputBGRA, cv::COLOR_BGR2BGRA);
    }

    if (x + overlay.cols > outputBGRA.cols ||
            y + overlay.rows > outputBGRA.rows) {
        std::cerr
                << "overlay image does not fit on the input image at the given position!"
                << std::endl;
        return;
    }

    std::vector<cv::Mat> overlayChannels(4);
    cv::split(overlay, overlayChannels);

    cv::Mat overlay16bit;
    switch (input.depth()) {
    case CV_8U:
        imageprocessing::put_image<cv::Vec4b, uchar>(overlay,
                                                     outputBGRA, x, y);
        break;
    case CV_16U:
        overlay.convertTo(overlay16bit, CV_16U, 65535.0 / 255.0);
        imageprocessing::put_image<cv::Vec4w, ushort>(overlay16bit,
                                                      outputBGRA, x, y);
        break;
    default:
        std::cerr << "unsupported image depth" << std::endl;
        return;
    }

    if (input.channels() == 1) {
        cv::cvtColor(outputBGRA, output, cv::COLOR_BGRA2GRAY);
    }

    else {
        cv::cvtColor(outputBGRA, output, cv::COLOR_BGRA2BGR);
    }
}

void imageprocessing::calculate_histogram(const cv::Mat &bgHisto,
                                          const cv::Mat &src, cv::Mat &dst,
                                          const uint8_t bit_depth, char color)
{
    if (bgHisto.empty()) {
        std::cout << "bg histo is empty" << std::endl;
        return;
    }
    if (src.empty()) {
        std::cout << "Error : src image is empty" << std::endl;
        return;
    }

    if (src.depth() == 2) {
        if (src.channels() == 3) {
            cv::Mat channels[3];
            cv::split(src, channels);

            cv::Mat tmp, output1, output2, output3;
            imageprocessing::calculate_histogram(
                        bgHisto, channels[0], output1, 16, color = 'B');
            imageprocessing::calculate_histogram(
                        bgHisto, channels[1], output2, 16, color = 'G');
            imageprocessing::calculate_histogram(
                        bgHisto, channels[2], output3, 16, color = 'R');

            cv::addWeighted(output1, 0.5, output2, 0.5, 0.0, tmp);
            cv::addWeighted(tmp, 0.5, output3, 0.5, 0.0, dst);

            return;
        }

        cv::Mat planes;
        planes = src.clone();

        int histSize = 1023;

        float range[] = { 0, 65536 };
        const float *histRange = { range };
        bool uniform = true, accumulate = false;

        cv::Mat hist;
        cv::calcHist(&planes, 1, 0, cv::Mat(), hist, 1, &histSize,
                     &histRange, uniform, accumulate);

        int hist_w = 3075, hist_h = 1150;
        int padding = 50;
        int bin_w = cvRound((double)hist_w / histSize);
        cv::Mat histImage = bgHisto.clone();
        cv::normalize(hist, hist, 0, histImage.rows - padding * 2,
                      cv::NORM_MINMAX, -1, cv::Mat());

        // create two lines for x and y axes
        cv::line(histImage, cv::Point(padding - 2, padding),
                 cv::Point(padding - 2, padding + hist_h + 2),
                 cv::Scalar(255), 2, 8, 0);
        cv::line(histImage, cv::Point(padding, padding + hist_h + 2),
                 cv::Point(padding + hist_w, padding + hist_h + 2),
                 cv::Scalar(255, 255, 255), 2, 8, 0);

        for (int i = 0; i < histSize; i++) {
            cv::Point point1(bin_w * (i) + padding,
                             hist_h + padding -
                             cvRound(hist.at<float>(i)));
            cv::Point point2(bin_w * (i) + padding,
                             hist_h + padding);
            cv::line(histImage, point1, point2,
                     cv::Scalar(color == 'B' ? 255 : 0,
                                color == 'G' ? 255 : 0,
                                color == 'R' ? 255 : 0),
                     3, 8, 0);
        }

        dst = histImage;
        return;
    }

    if (src.channels() == 3) {
        cv::Mat channels[3];
        cv::split(src, channels);

        cv::Mat tmp, output1, output2, output3;
        imageprocessing::calculate_histogram(bgHisto, channels[0],
                output1, 8, color = 'B');
        imageprocessing::calculate_histogram(bgHisto, channels[1],
                output2, 8, color = 'G');
        imageprocessing::calculate_histogram(bgHisto, channels[2],
                output3, 8, color = 'R');

        cv::addWeighted(output1, 0.5, output2, 0.5, 0.0, tmp);
        cv::addWeighted(tmp, 0.5, output3, 0.5, 0.0, dst);

        return;
    }

    cv::Mat planes;
    planes = src.clone();

    int histSize = 256;
    float range[] = { 0, 256 };

    const float *histRange = { range };
    bool uniform = true, accumulate = false;

    cv::Mat hist;
    cv::calcHist(&planes, 1, 0, cv::Mat(), hist, 1, &histSize, &histRange,
                 uniform, accumulate);

    int hist_w = 512, hist_h = 400;
    int padding = 50;
    int bin_w = cvRound((double)hist_w / histSize);
    cv::Mat histImage = bgHisto.clone();
    cv::normalize(hist, hist, 0, histImage.rows - padding * 2,
                  cv::NORM_MINMAX, -1, cv::Mat());

    // create two lines for x and y axes
    cv::line(histImage, cv::Point(padding - 2, padding),
             cv::Point(padding - 2, padding + hist_h + 2),
             cv::Scalar(255, 255, 255), 2, 8, 0);
    cv::line(histImage, cv::Point(padding, padding + hist_h + 2),
             cv::Point(padding + hist_w, padding + hist_h + 2),
             cv::Scalar(255, 255, 255), 2, 8, 0);

    for (int i = 0; i < histSize; i++) {
        cv::Point point1(bin_w * (i) + padding,
                         hist_h + padding - cvRound(hist.at<float>(i)));
        cv::Point point2(bin_w * (i) + padding, hist_h + padding);
        cv::line(histImage, point1, point2,
                 cv::Scalar(color == 'B' ? 255 : 0,
                            color == 'G' ? 255 : 0,
                            color == 'R' ? 255 : 0),
                 3, 8, 0);
    }

    dst = histImage;
}

void imageprocessing::adjust_colormap(const cv::Mat &input_frame,
                                      cv::Mat &output_frame,
                                      const uint8_t colormap_id)
{
    //  reference https://docs.opencv.org/4.x/d3/d50/group__imgproc__colormap.html
    //  COLORMAP_AUTUMN = 0
    //  COLORMAP_BONE = 1
    //  COLORMAP_JET  = 2
    //  COLORMAP_WINTER  = 3
    //  COLORMAP_RAINBOW  = 4
    //  COLORMAP_OCEAN  = 5
    //  COLORMAP_SUMMER  = 6
    //  COLORMAP_SPRING  = 7
    //  COLORMAP_COOL  = 8
    //  COLORMAP_HSV  = 9
    //  COLORMAP_PINK  = 10
    //  COLORMAP_HOT  = 11
    //  COLORMAP_PARULA  = 12
    //  COLORMAP_MAGMA  = 13
    //  COLORMAP_INFERNO  = 14
    //  COLORMAP_PLASMA  = 15
    //  COLORMAP_VIRIDIS  = 16
    //  COLORMAP_CIVIDIS  = 17
    //  COLORMAP_TWILIGHT  = 18
    //  COLORMAP_TWILIGHT_SHIFTED  = 19
    //  COLORMAP_TURBO  = 20
    //  COLORMAP_DEEPGREEN  = 21
    cv::applyColorMap(input_frame, output_frame, colormap_id);
}

void imageprocessing::adjust_level(const cv::Mat &input_frame,
                                   cv::Mat &output_frame,
                                   const int min_thr /*=0*/,
                                   const int max_thr /*=65535*/,
                                   const float gamma /*=1.0*/,
                                   const bool gamma_correction /*= true*/,
                                   uint8_t bit_depth /*= 16*/)
{
    if (input_frame.channels() == 3) {
        cv::Mat channels[3];
        cv::split(input_frame, channels);

        cv::Mat output1, output2, output3;
        imageprocessing::adjust_level(channels[0], output1, min_thr,
                max_thr, gamma, gamma_correction,
                bit_depth);
        imageprocessing::adjust_level(channels[1], output2, min_thr,
                max_thr, gamma, gamma_correction,
                bit_depth);
        imageprocessing::adjust_level(channels[2], output3, min_thr,
                max_thr, gamma, gamma_correction,
                bit_depth);

        cv::Mat output[3] = { output1, output2, output3 };
        cv::merge(output, 3, output_frame);
        return;
    }

    // level is black slider + white slider + gamma(midtone)
    if (input_frame.depth() == 2) {
        bit_depth = 16;
    } else {
        bit_depth = 8;
    }
    uint16_t MAX_PIXEL_VALUE = pow(2, bit_depth) - 1;

    // preprocess on input_frame
    if (input_frame.depth() == 2) {
        uint64_t thr_diff = max_thr - min_thr;
        uint64_t temp_value;

        output_frame = input_frame.clone();

        for (int y = 0; y < output_frame.rows; y++) {
            for (int x = 0; x < output_frame.cols; x++) {
                temp_value = uint64_t(
                            output_frame.at<uint16_t>(y, x));
                temp_value = ((temp_value - uint64_t(min_thr)) *
                              1.0 / thr_diff) *
                        MAX_PIXEL_VALUE;

                if (temp_value > MAX_PIXEL_VALUE)
                    temp_value = MAX_PIXEL_VALUE;

                else if (temp_value < 0)
                    temp_value = 0;

                output_frame.at<uint16_t>(y, x) =
                        uint16_t(temp_value);
            }
        }
    } else if (input_frame.depth() == 0) {
        int16_t thr_diff = max_thr - min_thr;
        int16_t temp_value;

        output_frame = input_frame.clone();

        for (int y = 0; y < output_frame.rows; y++) {
            for (int x = 0; x < output_frame.cols; x++) {
                temp_value =
                        int16_t(output_frame.at<uint8_t>(y, x));
                temp_value = ((temp_value - int16_t(min_thr)) *
                              1.0 / thr_diff) *
                        MAX_PIXEL_VALUE;

                if (temp_value > MAX_PIXEL_VALUE)
                    temp_value = MAX_PIXEL_VALUE;

                else if (temp_value < 0)
                    temp_value = 0;

                output_frame.at<uint8_t>(y, x) =
                        uint8_t(temp_value);
            }
        }
        //        if (gamma_correction) {
        //            // apply gamma correction using the lookup table
        //            // create LUT table
        //            cv::Mat LUT = cv::Mat::zeros(1, MAX_PIXEL_VALUE + 1, CV_8U);
        //            uchar* p = LUT.ptr();
        //            for (int i = 0; i < MAX_PIXEL_VALUE + 1; i++)
        //                p[i] = cv::saturate_cast<uchar>(pow(i / 255.0, gamma) * 255.0);

        //            cv::Mat temp = output_frame.clone();
        //            cv::LUT(temp, LUT, output_frame);
        //        }
    }
}


void imageprocessing::normalize_and_integrate_single_image(
        cv::Mat &input_frame, cv::Mat &output_frame, cv::Mat &gain_frame,
        cv::Mat &offset_frame, const uint8_t filter_size /*= 5*/,
        const uint8_t bit_depth /* = 16*/)
{
    uint16_t MAX_PIXEL_VALUE = pow(2, bit_depth) - 1;

    cv::Mat gain = gain_frame - offset_frame;
    uint16_t x = gain.rows / 2, y = gain.cols / 2;
    cv::Mat sample =
            cv::Mat(gain, cv::Rect(x - filter_size, y - filter_size,
                                   2 * filter_size, 2 * filter_size));
    float sample_mean = cv::mean(sample)[0];
    cv::Mat filter = cv::Mat::ones(gain.size(), CV_64F);
    int64_t temp;

    output_frame = input_frame.clone();

    for (int col = 0; col < filter.rows; col++)
        for (int row = 0; row < filter.cols; row++) {
            gain.at<uint16_t>(col, row) =
                    gain.at<uint16_t>(col, row) ?
                        gain.at<uint16_t>(col, row) :
                        1;
            filter.at<cv::float16_t>(col, row) =
                    static_cast<cv::float16_t>(
                        sample_mean /
                        gain.at<uint16_t>(col, row));
        }

    for (int col = 0; col < output_frame.rows; col++)
        for (int row = 0; row < output_frame.cols; row++) {
            if (output_frame.at<uint16_t>(col, row) <=
                    offset_frame.at<uint16_t>(col, row))
                output_frame.at<uint16_t>(col, row) =
                        offset_frame.at<uint16_t>(col, row);

            output_frame.at<uint16_t>(col, row) =
                    output_frame.at<uint16_t>(col, row) -
                    offset_frame.at<uint16_t>(col, row);

            if (output_frame.at<uint16_t>(col, row) == 0)
                output_frame.at<uint16_t>(col, row) = 1;

            temp = static_cast<int64_t>(
                        filter.at<cv::float16_t>(col, row) *
                        output_frame.at<uint16_t>(col, row));

            if (temp > MAX_PIXEL_VALUE)
                output_frame.at<uint16_t>(col, row) =
                        MAX_PIXEL_VALUE;
            else
                output_frame.at<uint16_t>(col, row) =
                        static_cast<uint16_t>(temp);
        }
}

void imageprocessing::adjust_image_by_kernel(
        const cv::Mat &input_frame, cv::Mat &output_frame,
        const int kernel_id /*=1*/,
        const cv::Mat &
        custom_kernel /* = (cv::Mat_<double>(3,3) << 0, -1, 0, -1, 5,-1, 0, -1, 0)*/
        ,
        const bool use_custom_kernel /*=false*/)
{
    // reference https://setosa.io/ev/image-kernels/

    if (use_custom_kernel)
        cv::filter2D(input_frame, output_frame, -1, custom_kernel,
                     cv::Point(-1, -1), 0, 4);
    else {
        cv::Mat kernel;

        switch (kernel_id) {
        // sharpen
        case 1:
            kernel = (cv::Mat_<double>(3, 3) << 0, -1, 0, -1, 5, -1,
                      0, -1, 0);
            break;
            // emboss
        case 2:
            kernel = (cv::Mat_<double>(3, 3) << -2, -1, 0, -1, 1, 1,
                      0, 1, 2);
            break;
            // bottom sobel
        case 3:
            kernel = (cv::Mat_<double>(3, 3) << -1, -2, -1, 0, 0, 0,
                      1, 2, 1);
            break;
            // left sobel
        case 4:
            kernel = (cv::Mat_<double>(3, 3) << 1, 0, -1, 2, 0, -2,
                      1, 0, -1);
            break;
            // right sobel
        case 5:
            kernel = (cv::Mat_<double>(3, 3) << -1, 0, 1, -2, 0, 2,
                      -1, 0, 1);
            break;
            // top sobel
        case 6:
            kernel = (cv::Mat_<double>(3, 3) << 1, 2, 1, 0, 0, 0,
                      -1, -2, -1);
            break;
            // custom sharpen
        case 7:
            kernel = (cv::Mat_<double>(3, 3) << -0.33, -0.33, -0.33,
                      -0.33, 4.2, -0.33, -0.33, -0.33, -0.33);
            break;
            // custom filter
        case 8:
            kernel = (cv::Mat_<double>(3, 3) << -0.25, -0.25, -0.25,
                      -0.25, 3, -0.25, -0.25, -0.25, -0.25);
            break;
        default:
            kernel = (cv::Mat_<double>(3, 3) << 0, -1, 0, -1, 5, -1,
                      0, -1, 0);
            break;
        }
        cv::filter2D(input_frame, output_frame, -1, kernel,
                     cv::Point(-1, -1), 0, 4);
    }
}

void imageprocessing::adjust_brightness(const cv::Mat &input_frame,
                                        cv::Mat &output_frame,
                                        const int brightness /*=0 */,
                                        const uint8_t bit_depth /* = 8*/)
{
    output_frame = input_frame.clone();
    cv::Mat BGR = output_frame.clone();
    cv::Mat HSV = cv::Mat::zeros(output_frame.size(), CV_8UC3);

    if (output_frame.channels() == 1) {
        cv::cvtColor(output_frame, BGR, cv::COLOR_GRAY2BGR);
    }

    cv::cvtColor(BGR, HSV, cv::COLOR_BGR2HSV);

    uint16_t MAX_PIXEL_VALUE = pow(2, bit_depth) - 1;
    uint8_t limit = MAX_PIXEL_VALUE - brightness;

    for (int row = 0; row < HSV.rows; row++)
        for (int col = 0; col < HSV.cols; col++) {
            if (HSV.at<cv::Vec3b>(row, col).val[2] > limit)
                HSV.at<cv::Vec3b>(row, col).val[2] =
                        MAX_PIXEL_VALUE;
            else
                HSV.at<cv::Vec3b>(row, col).val[2] +=
                        brightness;
        }

    cv::cvtColor(HSV, BGR, cv::COLOR_HSV2BGR);

    if (output_frame.channels() == 1) {
        cv::cvtColor(BGR, output_frame, cv::COLOR_BGR2GRAY);
        return;
    }

    output_frame = BGR;
}

void imageprocessing::adjust_contrast(const cv::Mat &input_frame,
                                      cv::Mat &output_frame,
                                      const double contrast /*=1.0*/)
{
    output_frame = input_frame.clone();
    cv::Mat BGR = cv::Mat::zeros(output_frame.size(), CV_8UC3);
    cv::Mat LAB = cv::Mat::zeros(output_frame.size(), CV_8UC3);
    cv::Ptr<cv::CLAHE> clahe = cv::createCLAHE(contrast, cv::Size(8, 8));
    std::vector<cv::Mat> mv;
    cv::Mat l = cv::Mat::zeros(output_frame.size(), CV_8UC1);
    cv::Mat cl = cv::Mat::zeros(output_frame.size(), CV_8UC1);

    if (output_frame.channels() == 1) {
        cv::cvtColor(output_frame, BGR, cv::COLOR_GRAY2BGR);
    } else {
        BGR = output_frame.clone();
    }

    cv::cvtColor(BGR, LAB, cv::COLOR_BGR2Lab);

    cv::split(LAB, mv);

    l = mv[0].clone();

    clahe->apply(l, cl);

    mv[0] = cl.clone();

    cv::merge(mv, LAB);

    cv::cvtColor(LAB, BGR, cv::COLOR_Lab2BGR);

    if (output_frame.channels() == 1) {
        cv::cvtColor(BGR, output_frame, cv::COLOR_BGR2GRAY);
        return;
    }

    output_frame = BGR;
}

void imageprocessing::draw_circle(const cv::Mat &input_frame,
                                  cv::Mat &output_frame, int x, int y,
                                  int width, int height)
{
    input_frame.copyTo(output_frame);
    cv::circle(output_frame, { x + int(width / 2), y + int(height / 2) },
               int(width / 2), { 0, 0, 0 }, 10);
}

void imageprocessing::draw_line(const cv::Mat &input_frame,
                                cv::Mat &output_frame, int startx, int starty,
                                int endx, int endy)
{
    input_frame.copyTo(output_frame);
    cv::line(output_frame, { startx, starty }, { endx, endy },
             { 255, 255, 255 }, 10, cv::LINE_8);
}

void imageprocessing::draw_rectangle(const cv::Mat &input_frame,
                                     cv::Mat &output_frame, int x, int y,
                                     int width, int height)
{
    input_frame.copyTo(output_frame);
    cv::rectangle(output_frame, cv::Rect(x, y, width, height),
                  { 255, 255, 255 }, 10);
}

void imageprocessing::show_edge(const cv::Mat &input_frame,
                                cv::Mat &output_frame,
                                const uint8_t method /*=1*/,
                                const double threshold1 /*=20*/,
                                const double threshold2 /*=20*/,
                                const int apertureSize /*= 3*/,
                                const bool L2gradient /*= false*/)
{
    output_frame = input_frame.clone();
    switch (method) {
    case 1:
        // Using Canny algorithm , that has these steps :
        // 1-Noise reduction using Gaussian filter
        // 2-Gradient calculation along the horizontal and vertical axis
        // 3-Non-Maximum suppression of false edges
        // 4-Double thresholding for segregating strong and weak edges
        // 5-Edge tracking by hysteresis
        cv::Canny(output_frame, output_frame, threshold1, threshold2,
                  apertureSize, L2gradient);

        break;
    case 2:

        if (input_frame.channels() == 3) {
            cv::Mat channels[3];
            cv::split(input_frame, channels);

            cv::Mat output1, output2, output3;
            imageprocessing::show_edge(channels[0], output1, method,
                    threshold1, threshold2,
                    apertureSize, L2gradient);
            imageprocessing::show_edge(channels[1], output2, method,
                    threshold1, threshold2,
                    apertureSize, L2gradient);
            imageprocessing::show_edge(channels[2], output3, method,
                    threshold1, threshold2,
                    apertureSize, L2gradient);

            output_frame = output1 + output2 + output3;

            return;
        }
        cv::Mat right_sobel = input_frame.clone();
        cv::Mat top_sobel = input_frame.clone();
        cv::Mat custom_sharpen = input_frame.clone();
        cv::Mat leveled_frame = input_frame.clone();
        output_frame = input_frame.clone();

        // level adjustment
        adjust_level(input_frame, leveled_frame, 90, 180, 1.0, true,
                     16);

        // custom sharpen
        adjust_image_by_kernel(leveled_frame, custom_sharpen, 8);

        // right sobel
        adjust_image_by_kernel(custom_sharpen, right_sobel, 5);

        // top sobel
        adjust_image_by_kernel(custom_sharpen, top_sobel, 6);

        // vector sum
        uint16_t temp;
        for (int row = 0; row < output_frame.rows; row++)
            for (int col = 0; col < output_frame.cols; col++)
                output_frame.at<uint16_t>(row, col) = sqrt(
                            (pow(right_sobel.at<uint16_t>(row, col),
                                 2) +
                             pow(top_sobel.at<uint16_t>(row, col),
                                 2)));

        break;
    }
}

void imageprocessing::add_edge(const cv::Mat &input_frame,
                               cv::Mat &output_frame,
                               const uint8_t method /*=1*/,
                               const double threshold1 /*=20*/,
                               const double threshold2 /*=20*/,
                               const int apertureSize /*= 3*/,
                               const bool L2gradient /*= false*/)
{
    cv::Mat edge;
    imageprocessing::show_edge(input_frame, edge, method, threshold1,
                               threshold2, apertureSize, L2gradient);

    if (input_frame.channels() == 3) {
        cv::Mat edges[3] = { edge, edge, edge };
        cv::merge(edges, 3, output_frame);
        edge = output_frame.clone();
    }

    // thickening the edges
    cv::Mat kernel = cv::getStructuringElement(cv::MORPH_ELLIPSE, { 3, 3 });
    cv::dilate(edge, output_frame, kernel, { -1, -1 }, 1);

    output_frame += input_frame;
}

// Compute the image size of the undistorted image
void computeUndistortedBoundary(/*in*/ cv::Size &image_size,
                                /*in*/ cv::Mat &K,
                                /*in*/ cv::Mat &distortionCoef,
                                /*out*/ cv::Mat &undistortedCorners,
                                /*out*/ double &dminx,
                                /*out*/ double &dminy,
                                /*out*/ double &dmaxx,
                                /*out*/ double &dmaxy)
{
#define LARGE_IMAGE_COORD_D (999999999.0)

    // Define the 4 image corners (original);
    cv::Mat distortedCorners(4, 1, CV_64FC2);
    distortedCorners.at<cv::Vec2d>(0, 0)[0] = 0; // Top-left
    distortedCorners.at<cv::Vec2d>(0, 0)[1] = 0;
    distortedCorners.at<cv::Vec2d>(1, 0)[0] =
            image_size.width - 1; // Top-right
    distortedCorners.at<cv::Vec2d>(1, 0)[1] = 0;
    distortedCorners.at<cv::Vec2d>(2, 0)[0] =
            image_size.width - 1; // Bottom-right
    distortedCorners.at<cv::Vec2d>(2, 0)[1] = image_size.height - 1;
    distortedCorners.at<cv::Vec2d>(3, 0)[0] = 0; // Bottom-left
    distortedCorners.at<cv::Vec2d>(3, 0)[1] = image_size.height - 1;

    // Undistorted the image corners
    cv::undistortPoints(distortedCorners, undistortedCorners, K,
                        distortionCoef);

    // Compute the extreme corners
    dminx = LARGE_IMAGE_COORD_D;
    dmaxx = -LARGE_IMAGE_COORD_D;
    dminy = LARGE_IMAGE_COORD_D;
    dmaxy = -LARGE_IMAGE_COORD_D;

    for (int cor = 0; cor < 4; cor++) {
        // Un-normalized point coordinates
        double normalized_x, normalized_y, non_normalized_x,
                non_normalized_y;
        normalized_x = undistortedCorners.at<cv::Vec2d>(cor, 0)[0];
        normalized_y = undistortedCorners.at<cv::Vec2d>(cor, 0)[1];
        non_normalized_x =
                normalized_x * K.at<double>(0, 0) + K.at<double>(0, 2);
        non_normalized_y =
                normalized_y * K.at<double>(1, 1) + K.at<double>(1, 2);

        // Assign the undistorted corners the non-normalized values
        undistortedCorners.at<cv::Vec2d>(cor, 0)[0] = non_normalized_x;
        undistortedCorners.at<cv::Vec2d>(cor, 0)[1] = non_normalized_y;

        // Determine the two extreme points as the top left and bottom right corners
        if (non_normalized_x < dminx)
            dminx = non_normalized_x;
        if (non_normalized_y < dminy)
            dminy = non_normalized_y;
        if (non_normalized_x > dmaxx)
            dmaxx = non_normalized_x;
        if (non_normalized_y > dmaxy)
            dmaxy = non_normalized_y;
    }
}

// Produce distorted point (out_x, out_y) from undistort (in_x, in_y) point
void distortPoint(cv::Mat &K, cv::Mat &distortionCoef, double in_x, double in_y,
                  /*out*/ double &out_x, /*out*/ double &out_y)
{
    // Camera parameters and distortion coefficients
    double fx = K.at<double>(0, 0);
    double fy = K.at<double>(1, 1);
    double cx = K.at<double>(0, 2);
    double cy = K.at<double>(1, 2);
    double k1 = distortionCoef.at<double>(0, 0);
    double k2 = distortionCoef.at<double>(0, 1);
    double p1 = distortionCoef.at<double>(0, 2);
    double p2 = distortionCoef.at<double>(0, 3);

    // Compute distorted points
    double x = (in_x - cx) / fx;
    double y = (in_y - cy) / fy;
    double r2 = x * x + y * y;
    double kcoef = 1 + k1 * r2 + k2 * r2 * r2;
    double x_ = x * kcoef + 2 * p1 * x * y + p2 * (r2 + 2 * x * x);
    double y_ = y * kcoef + p1 * (r2 + 2 * y * y) + 2 * p2 * x * y;
    out_x = x_ * fx + cx;
    out_y = y_ * fy + cy;
}

void imageprocessing::remove_distortion(
        cv::Mat &input_frame, cv::Mat &output_frame,
        const cv::Mat &mtx /*= (cv::Mat_<double>(3,3) << 1.0767, 0.0161, 0.0962,
                                                          0, 1.0733, 0.0800, 0, 0, 0.00010)*/
        ,
        const cv::Mat
        &dist /*= (cv::Mat_<double>(1,5) << -0.0054 ,0.0078 , 0.0001 ,
                                                           -0.0000 ,7.3066)*/
        ,
        const int method /*= 1*/)
{
    // 1. Construct the K matrix and distortion matrix
    cv::Mat K = mtx.clone();
    cv::Mat distortionCoef = dist.clone();

    // 2. Read-in the input image
    cv::Mat distorted_image = input_frame.clone();

    cv::Size image_size = distorted_image.size();

    // 3. Compute the new image size of the undistorted image
    //        Compute the (min_x, min_y) and (max_x, max_y) of the undistorted
    // image from the 4 boundary points.
    cv::Mat undistortedCorners;
    double dminx, dminy, dmaxx, dmaxy;
    computeUndistortedBoundary(image_size, K, distortionCoef,
                               /*out*/ undistortedCorners, dminx, dminy,
                               dmaxx, dmaxy);
    int new_image_width = int(dmaxx + 0.5) - int(dminx - 0.5);
    int new_image_height = int(dmaxy + 0.5) - int(dminy - 0.5);
    cv::Size new_image_size = cv::Size(
                new_image_width, new_image_height); // for undistorted_image

    switch (method) {
    case 1: {
        // 4. Use the OpenCV's functions to compute undistorted image
        // 4.1 Get the new K matrix with 0 distortion
        cv::Mat new_K = cv::getOptimalNewCameraMatrix(K, distortionCoef,
                                                      image_size,
                                                      /*alpha*/ 1,
                                                      new_image_size);
        // 4.2 Compute the undistortion and rectification transformation map
        cv::Mat map_x, map_y;
        cv::initUndistortRectifyMap(K, distortionCoef, cv::Mat(), new_K,
                                    new_image_size, CV_32FC1, map_x,
                                    map_y);
        cv::Mat undistorted_image_out1; // output undistorted image
        cv::remap(/*in*/ distorted_image, /*out*/ output_frame, map_x,
                  map_y, cv::INTER_LINEAR, cv::BORDER_TRANSPARENT);
        break;
    }
    case 2: {
        // 5. Perform the reverse distortion and create the undistorted image
        // using cv::remap 5.1 Initialise the map matrices
        cv::Mat map_x(new_image_height, new_image_width, CV_32F);
        cv::Mat map_y(new_image_height, new_image_width, CV_32F);
        // 5.2 Construct the corresponding maps between undistort and distort
        // point
        for (int y = 0; y < new_image_size.height; y++) {
            for (int x = 0; x < new_image_width; x++) {
                // Coordinates of undistorted points
                double v = dminy + y;
                double u = dminx + x;

                // Compute the distorted point
                double distortedx, distortedy;
                distortPoint(K, distortionCoef, u, v,
                             distortedx, distortedy);

                // Construct map_x, map_y
                map_x.at<float>(y, x) = (float)distortedx;
                map_y.at<float>(y, x) = (float)distortedy;
            }
        }
        // 5.3 Construct the undistorted image
        cv::Mat undistorted_image_out2; // output undistorted image
        cv::remap(/*in*/ distorted_image, /*out*/ output_frame, map_x,
                  map_y, cv::INTER_LINEAR, cv::BORDER_TRANSPARENT);
        break;
    }
    }
}

void imageprocessing::remove_border(const cv::Mat &input_frame,
                                    cv::Mat &output_frame,
                                    const cv::Rect &crop_region)
{
    // 2560x2560 Basler
    // 1729x977 IP Camera
    // cv::Rect crop_region(160, 160,2172, 2172);
    // cv::Rect crop_region(100, 100,1260, 700);
    cv::Mat c = input_frame(crop_region).clone();
    output_frame = c.clone();
}

void imageprocessing::Invert(const cv::Mat &input_frame, cv::Mat &output_frame)
{
    cv::bitwise_not(input_frame, output_frame);
}

void imageprocessing::adjust_sharpenning(const cv::Mat &input_frame,
                                         cv::Mat &output_frame, float amount,
                                         float radius)
{
    cv::Mat gaussianB, output;
    int filtRadius = ceil(
                radius * 2); // 2 standard deviations include > 95% of the area
    int filtSize = 2 * filtRadius + 1;

    cv::GaussianBlur(input_frame, gaussianB, cv::Size(filtSize, filtSize),
                     radius);
    cv::addWeighted(input_frame, 1 + amount, gaussianB, 0 - amount, 0,
                    output);

    output_frame = output.clone();
}

void imageprocessing::warp_perspective(
        const cv::Mat &input_frame, cv::Mat &output_frame,
        const std::vector<cv::Point2f> &roi_corners)
{
    std::vector<cv::Point2f> midpoints(4);
    std::vector<cv::Point2f> dst_corners(4);

    output_frame = input_frame.clone();

    midpoints[0] = (roi_corners[0] + roi_corners[1]) / 2;
    midpoints[1] = (roi_corners[1] + roi_corners[2]) / 2;
    midpoints[2] = (roi_corners[2] + roi_corners[3]) / 2;
    midpoints[3] = (roi_corners[3] + roi_corners[0]) / 2;

    dst_corners[0].x = 0;
    dst_corners[0].y = 0;
    dst_corners[1].x = (float)cv::norm(midpoints[1] - midpoints[3]);
    dst_corners[1].y = 0;
    dst_corners[2].x = dst_corners[1].x;
    dst_corners[2].y = (float)cv::norm(midpoints[0] - midpoints[2]);
    dst_corners[3].x = 0;
    dst_corners[3].y = dst_corners[2].y;

    cv::Size output_frame_size =
            cv::Size(cvRound(dst_corners[2].x), cvRound(dst_corners[2].y));
    cv::Mat M = cv::getPerspectiveTransform(roi_corners, dst_corners);
    cv::warpPerspective(output_frame, output_frame, M, output_frame_size);
}

// Note: there is a typo in function name
void imageprocessing::wrap_perspective(
        const cv::Mat &input_frame, cv::Mat &output_frame,
        const std::vector<cv::Point2f> &roi_corners)
{
    warp_perspective(input_frame, output_frame, roi_corners);
}

void imageprocessing::Stitch(
        std::vector<std::string> &input_frame_path, cv::Mat &output_frame,
        const int cols, const int rows,
        const int pattern /* 0 means verticaly , 1 means horizontaly */,
        const int padding)
{
    int indxCounter = 0;
    std::map<std::string, cv::Mat> storage;

    cv::Mat image_size = cv::imread(input_frame_path[0]);
    for (auto path = input_frame_path.begin();
         path != input_frame_path.end(); ++path) {
        cv::Mat input_frame = cv::imread(*path);
        input_frame.copyTo(output_frame);
        cv::copyMakeBorder(input_frame, output_frame, padding, padding,
                           padding, padding, cv::BORDER_CONSTANT,
                           cv::Scalar(0, 0, 0));
        storage.insert(std::pair<std::string, cv::Mat>(
                           std::to_string(indxCounter), output_frame));
        indxCounter++;
    }

    if (indxCounter != cols * rows)
        return;

    indxCounter = 0;
    std::vector<cv::Mat> stitchVector;
    if (pattern == 1) {
        for (int row = 0; row < rows; ++row) {
            std::vector<cv::Mat> imageVector;
            cv::Mat verticalImage;
            for (int col = 0; col < cols; ++col) {
                if (row % 2 == 0) {
                    imageVector.push_back(
                                storage[std::to_string(
                                indxCounter)]);
                } else {
                    imageVector.push_back(
                                storage[std::to_string(
                                indxCounter)]);
                }
                indxCounter++;
            }
            cv::hconcat(imageVector, verticalImage);
            stitchVector.push_back(verticalImage);
        }
        cv::Mat stitch_frame;
        cv::vconcat(stitchVector, stitch_frame);
        stitch_frame.copyTo(output_frame);
    } else if (pattern == 0) {
        for (int col = 0; col < cols; ++col) {
            std::vector<cv::Mat> imageVector;
            cv::Mat horizontalImage;
            for (int row = 0; row < rows; ++row) {
                if (col % 2 == 0) {
                    imageVector.push_back(
                                storage[std::to_string(
                                indxCounter)]);
                    if (imageVector.size() == rows)
                        reverse(imageVector.begin(),
                                imageVector.end());
                } else {
                    imageVector.push_back(
                                storage[std::to_string(
                                indxCounter)]);
                }
                indxCounter++;
            }
            cv::vconcat(imageVector, horizontalImage);
            stitchVector.push_back(horizontalImage);
        }
        cv::Mat stitch_frame;
        reverse(stitchVector.begin(), stitchVector.end());
        cv::hconcat(stitchVector, stitch_frame);
        stitch_frame.copyTo(output_frame);
    }

    cv::resize(output_frame, output_frame,
               cv::Size((int)(output_frame.cols) / 2,
                        (int)(output_frame.rows) / 2));

    cv::Mat channels[3];
    cv::split(output_frame, channels);

    if (cv::countNonZero(channels[0] != channels[1]) &&
            cv::countNonZero(channels[0] != channels[2]) &&
            cv::countNonZero(channels[1] != channels[2]))
        return;

    cv::cvtColor(output_frame, output_frame, cv::COLOR_BGR2GRAY);
}

void imageprocessing::remove_fisheyes_distortion(std::string input_frames_path,
                                                 const int blackSquersAxisX,
                                                 const int blackSquersAxisY,
                                                 cv::Mat &mtx, cv::Mat &k)
{
    cv::TermCriteria subpix_criteria = cv::TermCriteria(
                cv::TermCriteria::EPS + cv::TermCriteria::MAX_ITER, 30, 0.1);
    int calibration_flags =
            cv::fisheye::CALIB_RECOMPUTE_EXTRINSIC +
            /*cv::fisheye::CALIB_CHECK_COND+*/ cv::fisheye::CALIB_FIX_SKEW;
    cv::Mat objp = cv::Mat::zeros(1, blackSquersAxisX * blackSquersAxisY,
                                  CV_32FC3);

    int idx = 0;
    for (int i = 0; i < blackSquersAxisX; i++) {
        for (int j = 0; j < blackSquersAxisY; j++) {
            objp.at<cv::Vec3f>(0, idx)[0] = static_cast<float>(i);
            objp.at<cv::Vec3f>(0, idx)[1] = static_cast<float>(j);
            idx++;
        }
    }

    cv::Size image_shape;
    std::vector<cv::Mat> objpoints; // 3d point in real world space
    std::vector<std::vector<cv::Point2f> >
            imgpoints; // 2d points in image plane.
    std::vector<cv::String> images;
    cv::glob(input_frames_path, images);

    for (const auto &fname : images) {
        cv::Mat img = cv::imread(fname);
        if (image_shape == cv::Size()) {
            image_shape = img.size();
        } else {
            assert(image_shape == img.size());
        }
        cv::Mat gray;
        cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);
        // Find the chess board corners
        std::vector<cv::Point2f> corners;
        bool ret = cv::findChessboardCorners(
                    gray, cv::Size(blackSquersAxisX, blackSquersAxisY),
                    corners,
                    cv::CALIB_CB_ADAPTIVE_THRESH + cv::CALIB_CB_FAST_CHECK +
                    cv::CALIB_CB_NORMALIZE_IMAGE);
        // If found, add object points, image points (after refining them)
        if (ret) {
            objpoints.push_back(objp);
            cv::cornerSubPix(gray, corners, cv::Size(3, 3),
                             cv::Size(-1, -1), subpix_criteria);
            imgpoints.push_back(corners);
        }
    }

    int N_OK = objpoints.size();
    std::vector<cv::Mat> rvecs(N_OK, cv::Mat::zeros(1, 1, CV_64FC3));
    std::vector<cv::Mat> tvecs(N_OK, cv::Mat::zeros(1, 1, CV_64FC3));

    double rms = cv::fisheye::calibrate(
                objpoints, imgpoints, image_shape, k, mtx, rvecs, tvecs,
                calibration_flags,
                cv::TermCriteria(cv::TermCriteria::EPS +
                                 cv::TermCriteria::MAX_ITER,
                                 30, 1e-6));
}

void imageprocessing::average_of_images(std::string path, int count, cv::Mat &output_frame)
{

    std::vector<cv::Mat> input_frames ;
    for (int i = 0 ; i < count ; i++) {
        cv::Mat openCvImage ;
        openCvImage = cv::imread(path + std::to_string(i) + ".tiff", cv::IMREAD_UNCHANGED) ;
        input_frames.push_back(openCvImage) ;

        system(fmt::format("rm -f {}" , path + std::to_string(i) + ".tiff").c_str());
    }

    size_t images_count = input_frames.size();
    size_t images_rows_count = input_frames.data()->rows;
    size_t images_cols_count = input_frames.data()->cols;

    output_frame = cv::Mat::zeros(input_frames.data()->size(), CV_8U);
    cv::Mat tmp = cv::Mat::zeros(input_frames.data()->size(), CV_64F);


    // copy first image into temp image
    //    if (input_frames[0].depth() == 2) {
    //        for (int col = 0; col < images_cols_count; col++)
    //            for (int row = 0; row < images_rows_count; row++)
    //                tmp.at<uint64_t>(row, col) =
    //                        input_frames.data()->at<uint16_t>(row, col);

    //        std::cout <<  "+++++++++" << "tmp.at<uint64_t>(100,100) : " << tmp.at<uint64_t>(100, 100) << std::endl;
    //    } else {
    //        for (int col = 0; col < images_cols_count; col++)
    //            for (int row = 0; row < images_rows_count; row++)
    //                tmp.at<uint64_t>(row, col) =
    //                        input_frames.data()->at<uint8_t>(row, col);
    //    }


    // add all images to temp image
    //    if (input_frames[0].depth() == 2) {
    for (int i = 0; i < images_count; i++){
        for (int col = 0; col < images_cols_count; col++)
            for (int row = 0; row < images_rows_count; row++)
                tmp.at<uint64_t>(row, col) +=
                        input_frames[i].at<uint8_t>(row, col);
    }

    //    } else {
    //        for (int i = 1; i < images_count; i++)
    //            for (int col = 0; col < images_cols_count; col++)
    //                for (int row = 0; row < images_rows_count; row++)
    //                    tmp.at<uint64_t>(row, col) +=
    //                            input_frames[i].at<uint8_t>(row, col);
    //    }


    // average on temp image
    //    if (input_frames[0].depth() == 2) {
    for (int col = 0; col < images_cols_count; col++)
        for (int row = 0; row < images_rows_count; row++)
            output_frame.at<uint8_t>(row, col) =
                    tmp.at<uint64_t>(row, col) / images_count ;


    //    } else {
    //        for (int col = 0; col < images_cols_count; col++)
    //            for (int row = 0; row < images_rows_count; row++)
    //                output_frame.at<uint8_t>(row, col) =
    //                        tmp.at<uint64_t>(row, col) / images_count;
    //    }


}
