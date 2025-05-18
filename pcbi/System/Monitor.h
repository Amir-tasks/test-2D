#ifndef SYSTEM_MONITOR_H
#define SYSTEM_MONITOR_H

/* ---------------------------------------------------------------------
 * Luiz Carlos doleron @ 2021
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
 * See the GNU Affero Public License for more details.
 * ----------------------------------------------------------------------
 */

#include <iostream>
#include <fstream>
#include <sstream>
#include <sys/statvfs.h>
#include "config.h"

namespace system_monitor
{

struct CPU_stats
{
    // see http://www.linuxhowtos.org/manpages/5/proc.htm
    int user;
    int nice;
    int system;
    int idle;
    int iowait;
    int irq;
    int softirq;
    int steal;
    int guest;
    int guest_nice;

    int get_total_idle()
    const {
        return idle + iowait;
    }

    int get_total_active()
    const {
        return user + nice + system + irq + softirq + steal + guest + guest_nice;
    }

};

struct Memory_stats
{
    int total_memory;
    int available_memory;
    int total_swap;
    int free_swap;

    float get_memory_usage() {
        const float result	= static_cast<float>(total_memory - available_memory) / total_memory;
        return result;
    }

    float get_swap_usage() {
        const float result	= static_cast<float>(total_swap - free_swap) / total_swap;
        return result;
    }

};

CPU_stats read_cpu_data();

int get_val(const std::string &target, const std::string &content);

Memory_stats read_memory_data();

float get_cpu_usage(const CPU_stats &first, const CPU_stats &second);

float get_disk_usage(const std::string & disk);

//see https://unix.stackexchange.com/questions/304845/discrepancy-between-number-of-cores-and-thermal-zones-in-sys-class-thermal/342023

int find_thermalzone_index();

int get_thermalzone_temperature(int thermal_index);

float get_memory_max_size();
float get_memory_in_used();
float get_memory_usage();
}

#endif
