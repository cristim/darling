// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <libproc.h>
#include <string.h>
#include <string>

namespace caulk { namespace platform {

// The name of a process as the kernel has it, at most 16 characters. Empty if there is no such process.
__attribute__((visibility("default"))) std::string process_name(int pid)
{
	if (pid == 0) return "kernel_task";
	struct proc_bsdshortinfo info;
	if (proc_pidinfo(pid, PROC_PIDT_SHORTBSDINFO, 0, &info, sizeof(info)) != sizeof(info)) return std::string();
	return std::string(info.pbsi_comm, strnlen(info.pbsi_comm, sizeof(info.pbsi_comm)));
}

} }
