/*
 * PS5 Yamagi Quake II - Native Quake II port for PlayStation 5.
 * Copyright (C) 2026 BlackBearReloaded
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef PS5_REFRESH_H
#define PS5_REFRESH_H

/*
 * The official ps5-opengl SDK presents at 1080p60 until the application asks for
 * more (eglSetDisplayRefreshPS5, before eglInitialize). The game always asks for
 * 120 Hz; a display that cannot show it keeps presenting at 60 Hz. The title's
 * param.json declares the 120 Hz capability (attribute3 0x80040).
 */
#define PS5_YQ2_REFRESH_HZ 120

#endif
