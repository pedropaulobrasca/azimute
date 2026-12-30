// What Blood has no call for: a fixed working folder and a log file that also catches the text of a crash.
#include <windows.h>
#include <io.h>
#include <stdint.h>
#include <stdio.h>

#define LOG_PATH L"cache\\azimute.log"

// Runs from the exe's folder whatever started it, and points stderr (where Blood reports a crash) at the log.
// 1 = the log is open.
int32_t azimute_open_log(void) {
    wchar_t dir[32768];
    DWORD n = GetModuleFileNameW(NULL, dir, 32768);
    if (n > 0 && n < 32768) {
        while (n > 0 && dir[n - 1] != L'\\') n--;
        dir[n] = 0;
        SetCurrentDirectoryW(dir);
    }
    CreateDirectoryW(L"cache", NULL);
    WIN32_FILE_ATTRIBUTE_DATA at;
    if (GetFileAttributesExW(LOG_PATH, GetFileExInfoStandard, &at) && at.nFileSizeLow > 512 * 1024)
        MoveFileExW(LOG_PATH, L"cache\\azimute.old.log", MOVEFILE_REPLACE_EXISTING);
    HANDLE h = CreateFileW(LOG_PATH, FILE_APPEND_DATA | SYNCHRONIZE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                           NULL, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    if (h == INVALID_HANDLE_VALUE) return 0;
    SetStdHandle(STD_ERROR_HANDLE, h);
    return 1;
}

// One line with the local time.
void azimute_log(const uint8_t *text, size_t len) {
    SYSTEMTIME t;
    char line[600];
    GetLocalTime(&t);
    int n = snprintf(line, sizeof line, "%04d-%02d-%02d %02d:%02d:%02d  %.*s\r\n", t.wYear, t.wMonth, t.wDay,
                     t.wHour, t.wMinute, t.wSecond, (int)(len > 500 ? 500 : len), (const char *)text);
    DWORD done;
    if (n > 0) WriteFile(GetStdHandle(STD_ERROR_HANDLE), line, (DWORD)n, &done, NULL);
}
