// Windows and Linux have a title bar of their own, and no menu bar. See src/window_mac.m.
#include <stdbool.h>
#include <stddef.h>

void transfuse_window_zoom(void) {}
void transfuse_window_start(void) {}
void transfuse_window_field(float x, float y, float w, float h) {}
void transfuse_window_keys(unsigned ch, bool shift) {}
bool transfuse_window_pick(int kind, const unsigned char *title, size_t title_n, const unsigned char *name, size_t name_n) { return false; }
int transfuse_window_picked(unsigned char *out, size_t n) { return 0; }
bool transfuse_window_doubled(float *x, float *y, float *w) { return false; }
unsigned transfuse_window_clicks(void) { return 0; }
bool transfuse_window_settings(void) { return false; }
bool transfuse_window_intel(void) { return false; }
long long transfuse_keys_inflate(const unsigned char *from, size_t n, unsigned char *out, size_t out_n) { return -1; }

#ifdef _WIN32
#include <limits.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>
#include <ole2.h>
#include <shellapi.h>
#pragma comment(lib, "advapi32")
#pragma comment(lib, "ole32")
#pragma comment(lib, "shell32")

// The part of the screen without the taskbar. The window opens on the screen of the window in front.
static bool room_at(HWND w, RECT *room) {
    MONITORINFO on = { .cbSize = sizeof on };
    if (!GetMonitorInfoW(MonitorFromWindow(w, MONITOR_DEFAULTTOPRIMARY), &on)) return false;
    *room = on.rcWork;
    return true;
}

// The window opens without the zoom, which then makes it larger. So this leaves room for that, and for the frame.
void transfuse_window_fit(float *w, float *h, float zoom) {
    RECT room, frame = { 0 };
    UINT dpi = GetDpiForSystem();
    if (!room_at(GetForegroundWindow(), &room) || !AdjustWindowRectExForDpi(&frame, WS_OVERLAPPEDWINDOW, FALSE, 0, dpi)) return;
    float scale = zoom * (float)dpi / 96;
    int most_w = (int)((float)((room.right - room.left) - (frame.right - frame.left)) / scale);
    int most_h = (int)((float)((room.bottom - room.top) - (frame.bottom - frame.top)) / scale);
    if (*w > (float)most_w) *w = (float)most_w;
    if (*h > (float)most_h) *h = (float)most_h;
}

// F11 takes the title bar away and covers the whole screen.
static bool full_screen(HWND w) {
    MONITORINFO on = { .cbSize = sizeof on };
    RECT at;
    return (GetWindowLongW(w, GWL_STYLE) & WS_CAPTION) != WS_CAPTION && GetWindowRect(w, &at)
        && GetMonitorInfoW(MonitorFromWindow(w, MONITOR_DEFAULTTOPRIMARY), &on) && EqualRect(&at, &on.rcMonitor);
}

static BOOL CALLBACK own_window(HWND w, LPARAM found) {
    if (!IsWindowVisible(w) || ((GetWindowLongW(w, GWL_STYLE) & WS_CAPTION) != WS_CAPTION && !full_screen(w))) return TRUE;
    *(HWND *)found = w;
    return FALSE;
}

static HWND main_window(void) {
    HWND w = NULL;
    EnumThreadWindows(GetCurrentThreadId(), own_window, (LPARAM)&w);
    return w;
}

bool transfuse_window_size(float *w, float *h) {
    HWND now = main_window();
    return now && !IsIconic(now) && !full_screen(now);
}

bool transfuse_window_maximised(void) {
    HWND w = main_window();
    return w && IsZoomed(w);
}

void transfuse_window_maximise(void) {
    HWND w = main_window();
    // A shortcut can open the app minimised.
    if (w && !IsIconic(w)) ShowWindow(w, SW_MAXIMIZE);
}

// The window that must stay as it is, and where it was.
static HWND held;
static RECT held_at;

void transfuse_window_hold(void) {
    HWND w = NULL;
    EnumThreadWindows(GetCurrentThreadId(), own_window, (LPARAM)&w);
    held = w && !IsIconic(w) && (IsZoomed(w) || full_screen(w)) && GetWindowRect(w, &held_at) ? w : NULL;
}

void transfuse_window_inside(void) {
    HWND w = held;
    RECT at, room;
    if (w) {
        // The last flag is for a small screen, where the least size of the window with a large zoom is more than the screen has.
        SetWindowPos(w, NULL, held_at.left, held_at.top, held_at.right - held_at.left, held_at.bottom - held_at.top,
            SWP_NOZORDER | SWP_NOACTIVATE | SWP_NOSENDCHANGING);
    } else {
        EnumThreadWindows(GetCurrentThreadId(), own_window, (LPARAM)&w);
        if (!w || IsIconic(w) || !GetWindowRect(w, &at) || !room_at(w, &room)) return;
        int width = min(at.right - at.left, room.right - room.left), height = min(at.bottom - at.top, room.bottom - room.top);
        int x = max(room.left, min(at.left, room.right - width)), y = max(room.top, min(at.top, room.bottom - height));
        if (x != at.left || y != at.top || width != at.right - at.left || height != at.bottom - at.top)
            SetWindowPos(w, NULL, x, y, width, height, SWP_NOZORDER | SWP_NOACTIVATE);
    }
    // Windows says nothing if the size is the same as before the zoom, but there is more or less room in it now.
    if (GetClientRect(w, &at)) SendMessageW(w, WM_SIZE, IsZoomed(w) ? SIZE_MAXIMIZED : SIZE_RESTORED, MAKELPARAM(at.right, at.bottom));
}

// Blood's ui package wakes the app when this changes.
bool transfuse_window_light(void) {
    DWORD light = 0, size = sizeof light;
    return !RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
        L"AppsUseLightTheme", RRF_RT_REG_DWORD, NULL, &light, &size) && light;
}

// Windows gives an app with a window no terminal, so this joins the one that started it. If the output goes to a
// file or another program, it stays that way.
void transfuse_window_console(void) {
    const DWORD ids[2] = { STD_OUTPUT_HANDLE, STD_ERROR_HANDLE };
    HANDLE had[2];
    for (int i = 0; i < 2; i++) {
        had[i] = GetStdHandle(ids[i]);
        if (had[i] == INVALID_HANDLE_VALUE || GetFileType(had[i]) == FILE_TYPE_UNKNOWN) had[i] = NULL;
    }
    AttachConsole(ATTACH_PARENT_PROCESS);
    for (int i = 0; i < 2; i++) {
        HANDLE h = had[i] ? had[i] : CreateFileW(L"CONOUT$", GENERIC_READ | GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE, NULL, OPEN_EXISTING, 0, NULL);
        if (h != INVALID_HANDLE_VALUE) SetStdHandle(ids[i], h);
    }
}

int transfuse_window_path(unsigned char *out, size_t n) {
    static wchar_t path[4096];
    DWORD length = GetModuleFileNameW(NULL, path, 4096);
    return length && length < 4096 ? WideCharToMultiByte(CP_UTF8, 0, path, (int)length, (char *)out, (int)n, NULL, NULL) : 0;
}

static HWND drop_hwnd;
static bool win_dragging;
static char win_dropped[4096];
static int win_dropped_len;

static bool importable_ext(const wchar_t *path) {
    const wchar_t *dot = wcsrchr(path, L'.');
    if (!dot) return false;
    return !_wcsicmp(dot, L".json") || !_wcsicmp(dot, L".yaml") || !_wcsicmp(dot, L".yml") || !_wcsicmp(dot, L".zip");
}

static bool pick_drop_file(IDataObject *data, char *out, int out_n, int *out_len) {
    FORMATETC fmt = { CF_HDROP, NULL, DVASPECT_CONTENT, -1, TYMED_HGLOBAL };
    STGMEDIUM med = { 0 };
    if (!data || FAILED(data->lpVtbl->GetData(data, &fmt, &med))) return false;
    HDROP hdrop = (HDROP)med.hGlobal;
    UINT count = DragQueryFileW(hdrop, 0xFFFFFFFF, NULL, 0);
    bool found = false;
    static wchar_t wide[4096];
    for (UINT i = 0; i < count; i++) {
        UINT len = DragQueryFileW(hdrop, i, wide, 4096);
        if (!len || len >= 4096) continue;
        DWORD attrs = GetFileAttributesW(wide);
        if (attrs == INVALID_FILE_ATTRIBUTES || (attrs & FILE_ATTRIBUTE_DIRECTORY)) continue;
        if (!importable_ext(wide)) continue;
        if (out && out_len) {
            int n = WideCharToMultiByte(CP_UTF8, 0, wide, (int)len, out, out_n, NULL, NULL);
            if (n > 0) { *out_len = n; found = true; break; }
        } else {
            found = true;
            break;
        }
    }
    ReleaseStgMedium(&med);
    return found;
}

static HRESULT STDMETHODCALLTYPE drop_qi(IDropTarget *self, REFIID riid, void **out) {
    if (IsEqualIID(riid, &IID_IUnknown) || IsEqualIID(riid, &IID_IDropTarget)) { *out = self; return S_OK; }
    *out = NULL;
    return E_NOINTERFACE;
}
static ULONG STDMETHODCALLTYPE drop_ref(IDropTarget *self) { return 1; }
static HRESULT STDMETHODCALLTYPE drop_enter(IDropTarget *self, IDataObject *data, DWORD keys, POINTL pt, DWORD *effect) {
    bool ok = pick_drop_file(data, NULL, 0, NULL);
    if (win_dragging != ok) {
        win_dragging = ok;
        if (drop_hwnd) PostMessageW(drop_hwnd, WM_NULL, 0, 0);
    }
    *effect = ok ? DROPEFFECT_COPY : DROPEFFECT_NONE;
    return S_OK;
}
static HRESULT STDMETHODCALLTYPE drop_over(IDropTarget *self, DWORD keys, POINTL pt, DWORD *effect) {
    *effect = win_dragging ? DROPEFFECT_COPY : DROPEFFECT_NONE;
    return S_OK;
}
static HRESULT STDMETHODCALLTYPE drop_leave(IDropTarget *self) {
    if (win_dragging) {
        win_dragging = false;
        if (drop_hwnd) PostMessageW(drop_hwnd, WM_NULL, 0, 0);
    }
    return S_OK;
}
static HRESULT STDMETHODCALLTYPE drop_drop(IDropTarget *self, IDataObject *data, DWORD keys, POINTL pt, DWORD *effect) {
    win_dragging = false;
    int len = 0;
    bool ok = pick_drop_file(data, win_dropped, (int)sizeof win_dropped, &len);
    if (ok) win_dropped_len = len;
    *effect = ok ? DROPEFFECT_COPY : DROPEFFECT_NONE;
    if (drop_hwnd) {
        if (ok) SetForegroundWindow(drop_hwnd);
        PostMessageW(drop_hwnd, WM_NULL, 0, 0);
    }
    return S_OK;
}

static IDropTargetVtbl drop_vtbl = { drop_qi, drop_ref, drop_ref, drop_enter, drop_over, drop_leave, drop_drop };
static IDropTarget drop_target = { &drop_vtbl };

static void enable_drop_win(void) {
    if (drop_hwnd) return;
    HWND w = NULL;
    EnumThreadWindows(GetCurrentThreadId(), own_window, (LPARAM)&w);
    if (!w) return;
    OleInitialize(NULL);
    if (SUCCEEDED(RegisterDragDrop(w, &drop_target))) drop_hwnd = w;
}

bool transfuse_window_dragging(void) {
    enable_drop_win();
    return win_dragging;
}

int transfuse_window_dropped(unsigned char *out, size_t n) {
    enable_drop_win();
    if (!win_dropped_len) return 0;
    int len = win_dropped_len;
    win_dropped_len = 0;
    if ((size_t)len > n) return 0;
    memcpy(out, win_dropped, (size_t)len);
    return len;
}

#include <wincrypt.h>
#include <ncrypt.h>
#pragma comment(lib, "crypt32")
#pragma comment(lib, "ncrypt")

static HCERTSTORE own_store(void) {
    return CertOpenStore(CERT_STORE_PROV_SYSTEM_W, 0, 0, CERT_SYSTEM_STORE_CURRENT_USER, L"Transfuse");
}

static bool has_saved_key(PCCERT_CONTEXT c) {
    DWORD n = 0;
    return CertGetCertificateContextProperty(c, CERT_KEY_PROV_INFO_PROP_ID, NULL, &n);
}

static void delete_key(PCCERT_CONTEXT c) {
    HCRYPTPROV_OR_NCRYPT_KEY_HANDLE key;
    DWORD kind;
    BOOL ours;
    if (has_saved_key(c) && CryptAcquireCertificatePrivateKey(c, CRYPT_ACQUIRE_ONLY_NCRYPT_KEY_FLAG | CRYPT_ACQUIRE_SILENT_FLAG, NULL, &key, &kind, &ours))
        NCryptDeleteKey(key, NCRYPT_SILENT_FLAG);
}

// See src/keys.blood. Windows takes the file in twice: once in memory, to see whether the store has its certificate, and once to keep it.
int transfuse_keys_load(const unsigned char *path, size_t n, const unsigned char *pass, size_t pass_n, unsigned char *print, size_t print_n) {
    // Such a file is a few KB.
    static BYTE file[1 << 20];
    static wchar_t name[32768];
    wchar_t word[512] = { 0 };
    CRYPT_DATA_BLOB blob = { 0, file };
    int length = MultiByteToWideChar(CP_UTF8, 0, (const char *)path, (int)n, name, 32767);
    name[length] = 0;
    HANDLE from = CreateFileW(name, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (from == INVALID_HANDLE_VALUE) return 2;
    BOOL got = ReadFile(from, file, sizeof file, &blob.cbData, NULL);
    CloseHandle(from);
    if (!got || !PFXIsPFXBlob(&blob)) return 2;
    if (pass_n && !MultiByteToWideChar(CP_UTF8, 0, (const char *)pass, (int)pass_n, word, 511)) return 1;
    const wchar_t *with = word;
    HCERTSTORE read = PFXImportCertStore(&blob, with, PKCS12_ALWAYS_CNG_KSP | PKCS12_NO_PERSIST_KEY);
    // No passphrase can also mean none at all.
    if (!read && !pass_n) read = PFXImportCertStore(&blob, with = NULL, PKCS12_ALWAYS_CNG_KSP | PKCS12_NO_PERSIST_KEY);
    if (!read) return GetLastError() == ERROR_INVALID_PASSWORD ? 1 : 2;

    int result = 4;
    PCCERT_CONTEXT one = CertFindCertificateInStore(read, X509_ASN_ENCODING, 0, CERT_FIND_HAS_PRIVATE_KEY, NULL, NULL), old = NULL;
    HCERTSTORE store = own_store();
    BYTE hash[20];
    DWORD size = sizeof hash;
    if (!one) result = 3;
    else if (store && print_n == 40 && CertGetCertificateContextProperty(one, CERT_SHA1_HASH_PROP_ID, hash, &size)) {
        for (int i = 0; i < 40; i++) print[i] = "0123456789ABCDEF"[i % 2 ? hash[i / 2] & 15 : hash[i / 2] >> 4];
        old = CertFindCertificateInStore(store, X509_ASN_ENCODING, 0, CERT_FIND_EXISTING, one, NULL);
        if (old && has_saved_key(old)) result = 0;
        else {
            HCERTSTORE kept = PFXImportCertStore(&blob, with, PKCS12_ALWAYS_CNG_KSP | CRYPT_USER_KEYSET);
            if (kept) {
                result = 0;
                for (PCCERT_CONTEXT c = NULL; (c = CertEnumCertificatesInStore(kept, c));)
                    if (!CertAddCertificateContextToStore(store, c, CERT_STORE_ADD_REPLACE_EXISTING, NULL)) { delete_key(c); result = 4; }
                CertCloseStore(kept, 0);
            }
        }
    }
    if (old) CertFreeCertificateContext(old);
    if (one) CertFreeCertificateContext(one);
    if (store) CertCloseStore(store, 0);
    CertCloseStore(read, 0);
    SecureZeroMemory(word, sizeof word);
    return result;
}

void transfuse_keys_clear(void) {
    HCERTSTORE store = own_store();
    if (!store) return;
    for (PCCERT_CONTEXT c; (c = CertEnumCertificatesInStore(store, NULL));) {
        delete_key(c);
        // This frees it too.
        if (!CertDeleteCertificateFromStore(c)) break;
    }
    CertCloseStore(store, 0);
}

// Windows knows encodings by number.
static UINT page_of(const char *name) {
    static const struct { const char *name; UINT page; } pages[] = {
        { "gb18030", 54936 }, { "big5", 950 }, { "shift_jis", 932 }, { "windows-31j", 932 }, { "euc-jp", 20932 }, { "iso-2022-jp", 50220 }, { "euc-kr", 949 },
        { "koi8-r", 20866 }, { "koi8-u", 21866 }, { "macintosh", 10000 }, { "ibm866", 866 }, { "tis-620", 874 }, { "windows-874", 874 },
    };
    for (size_t i = 0; i < sizeof pages / sizeof *pages; i++) if (!strcmp(name, pages[i].name)) return pages[i].page;
    if (!strncmp(name, "windows-125", 11) || !strncmp(name, "iso-8859-", 9)) return (UINT)atoi(name + (name[0] == 'w' ? 8 : 9)) + (name[0] == 'w' ? 0 : 28590);
    return 0;
}

// See src/keys.blood.
long long transfuse_keys_utf8(const unsigned char *name, size_t name_n, const unsigned char *text, size_t n, unsigned char *out, size_t out_n) {
    char word[32] = { 0 };
    if (name_n >= sizeof word || n > INT_MAX) return 0;
    memcpy(word, name, name_n);
    wchar_t *wide = NULL;
    int count = 0;
    if (!strncmp(word, "utf-16", 6)) {
        bool swap = !strcmp(word, "utf-16be") || (n > 1 && text[0] == 254 && text[1] == 255);
        size_t at = n > 1 && ((text[0] == 254 && text[1] == 255) || (text[0] == 255 && text[1] == 254)) ? 2 : 0;
        wide = malloc(n + 2);
        for (; wide && at + 1 < n; at += 2) wide[count++] = (wchar_t)(swap ? text[at] << 8 | text[at + 1] : text[at + 1] << 8 | text[at]);
    } else {
        UINT page = page_of(word);
        int need = page ? MultiByteToWideChar(page, 0, (const char *)text, (int)n, NULL, 0) : 0;
        wide = need ? malloc((size_t)need * 2) : NULL;
        if (wide) count = MultiByteToWideChar(page, 0, (const char *)text, (int)n, wide, need);
    }
    int size = count ? WideCharToMultiByte(CP_UTF8, 0, wide, count, NULL, 0, NULL, NULL) : 0;
    if (size && (size_t)size == out_n) WideCharToMultiByte(CP_UTF8, 0, wide, count, (char *)out, size, NULL, NULL);
    free(wide);
    return size;
}
#else
void transfuse_window_fit(float *w, float *h, float zoom) {}
void transfuse_window_hold(void) {}
void transfuse_window_inside(void) {}
int transfuse_keys_load(const unsigned char *path, size_t n, const unsigned char *pass, size_t pass_n, unsigned char *print, size_t print_n) { return 4; }
void transfuse_keys_clear(void) {}

#include <errno.h>
#include <iconv.h>
#include <unistd.h>
#include <string.h>

// See src/keys.blood.
long long transfuse_keys_utf8(const unsigned char *name, size_t name_n, const unsigned char *text, size_t n, unsigned char *out, size_t out_n) {
    char word[32] = { 0 }, part[4096];
    if (name_n >= sizeof word) return 0;
    memcpy(word, name, name_n);
    if (!strncmp(word, "utf-16", 6)) {
        bool big = !strcmp(word, "utf-16be");
        if (n > 1 && ((text[0] == 254 && text[1] == 255) || (text[0] == 255 && text[1] == 254))) { big = text[0] == 254; text += 2; n -= 2; }
        strcpy(word, big ? "utf-16be" : "utf-16le");
    }
    iconv_t with = iconv_open("UTF-8", word);
    if (with == (iconv_t)-1) return 0;
    char *from = (char *)text;
    size_t size = 0, bad = 0;
    while (n) {
        char *to = part;
        size_t room = sizeof part;
        bool stuck = iconv(with, &from, &n, &to, &room) == (size_t)-1 && errno != E2BIG;
        size_t came = sizeof part - room;
        if (out_n >= size + came) memcpy(out + size, part, came);
        size += came;
        if (stuck) {
            // A byte that means nothing shows as a question mark.
            if (out_n > size) out[size] = '?';
            size++; bad++; from++; n--;
        }
    }
    iconv_close(with);
    return bad > size / 2 ? 0 : (long long)size;
}
void transfuse_window_console(void) {}
int transfuse_window_path(unsigned char *out, size_t n) {
    ssize_t length = readlink("/proc/self/exe", (char *)out, n);
    return length > 0 && (size_t)length < n ? (int)length : 0;
}
// See Picker.ask_theme in src/pick.blood.
bool transfuse_window_light(void) { return false; }

// Blood's window calls this when it changes, after the changes in tools/drop.
static void *shell;
static void (*maximiser)(void *shell);
static bool large, full;
void transfuse_window_state(void *is, void (*maximise)(void *shell), bool is_large, bool is_full) {
    shell = is;
    maximiser = maximise;
    large = is_large;
    full = is_full;
}
bool transfuse_window_size(float *w, float *h) { return !full; }
bool transfuse_window_maximised(void) { return large; }
void transfuse_window_maximise(void) { if (maximiser) maximiser(shell); }

// Dragging a file onto the window. Blood's window calls the next two, after the changes in tools/drop.
#include <stdio.h>
#include <strings.h>
#include <sys/stat.h>
static char drop_path[4096];
static bool drag_over, drop_done;

static bool importable(const char *path) {
    const char *dot = strrchr(path, '.');
    struct stat is;
    return dot && (!strcasecmp(dot, ".json") || !strcasecmp(dot, ".yaml") || !strcasecmp(dot, ".yml") || !strcasecmp(dot, ".zip")) && !stat(path, &is) && S_ISREG(is.st_mode);
}

// Takes the addresses of the dragged files, one in each line, or nothing when they leave. Says whether one can be imported.
bool transfuse_window_drag(const char *list, size_t n) {
    drag_over = false;
    for (const char *end = list + n; list && list < end && !drag_over;) {
        const char *line = list, *stop = line;
        while (stop < end && *stop != '\r' && *stop != '\n') stop++;
        list = stop + 1;
        // The name of this computer can come before the path.
        if (stop - line < 8 || strncmp(line, "file://", 7) || !(line = memchr(line + 7, '/', (size_t)(stop - line) - 7))) continue;
        size_t size = 0;
        for (; line < stop && size < sizeof drop_path - 1; line++) {
            unsigned byte = (unsigned char)*line;
            if (byte == '%' && stop - line > 2 && sscanf(line + 1, "%2x", &byte) == 1) line += 2;
            drop_path[size++] = (char)byte;
        }
        drop_path[size] = 0;
        drag_over = line == stop && importable(drop_path);
    }
    return drag_over;
}

void transfuse_window_drop(void) {
    drop_done = drag_over;
    drag_over = false;
}

bool transfuse_window_dragging(void) { return drag_over; }
int transfuse_window_dropped(unsigned char *out, size_t n) {
    size_t size = drop_done ? strlen(drop_path) : 0;
    drop_done = false;
    if (size > n) return 0;
    memcpy(out, drop_path, size);
    return (int)size;
}
#endif
