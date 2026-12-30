/* the airline a plane flies for, by the first three letters of its callsign: ICAO's designator, DLH for
 * LUFTHANSA. the names in capitals and English letters, as the screen writes them. ui.c airline_name looks
 * one up. no Russian airline is in it.
 * made from OpenFlights' airline database (https://openflights.org/data.php), under the Open Database
 * License 1.0 (https://opendatacommons.org/licenses/odbl/1-0/), and so under it too.
 * written by tools/AirlineBake, don't edit: AirlineBake airlines.dat core */
#pragma once
#include <stdint.h>

#define AIRLINES 966
extern const char     AIRLINE_CODE[AIRLINES][3];   /* sorted, for a binary search; no 0 after each */
extern const uint16_t AIRLINE_AT[AIRLINES];        /* where its name starts in AIRLINE_NAMES */
typedef struct { char code[4]; const char *name; } zh_airline_t;
extern const zh_airline_t ZH_AIRLINE[];             /* zh_airlines.c: the ones with a Chinese name, sorted by code */
extern const int ZH_AIRLINES;
extern const char     AIRLINE_NAMES[];             /* each name ended by a 0 */
