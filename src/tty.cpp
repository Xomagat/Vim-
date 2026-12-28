#include <cstdint>

#ifdef _WIN32
#include <windows.h>
#include <conio.h>
static DWORD orig_in_mode = 0;
static DWORD orig_out_mode = 0;
#else
#include <termios.h>
#include <unistd.h>
#include <sys/ioctl.h>
static struct termios orig_termios;
#endif

extern "C" {

void tty_enable_raw() {
#ifdef _WIN32
    HANDLE hIn = GetStdHandle(STD_INPUT_HANDLE);
    HANDLE hOut = GetStdHandle(STD_OUTPUT_HANDLE);
    GetConsoleMode(hIn, &orig_in_mode);
    GetConsoleMode(hOut, &orig_out_mode);
    SetConsoleMode(hIn, ENABLE_EXTENDED_FLAGS);
    SetConsoleMode(hOut, orig_out_mode | ENABLE_VIRTUAL_TERMINAL_PROCESSING);
#else
    tcgetattr(STDIN_FILENO, &orig_termios);
    struct termios raw = orig_termios;
    raw.c_iflag &= ~(BRKINT | ICRNL | INPCK | ISTRIP | IXON);
    raw.c_oflag &= ~(OPOST);
    raw.c_cflag |= (CS8);
    raw.c_lflag &= ~(ECHO | ICANON | IEXTEN | ISIG);
    raw.c_cc[VMIN] = 1;
    raw.c_cc[VTIME] = 0;
    tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw);
#endif
}

void tty_disable_raw() {
#ifdef _WIN32
    SetConsoleMode(GetStdHandle(STD_INPUT_HANDLE), orig_in_mode);
    SetConsoleMode(GetStdHandle(STD_OUTPUT_HANDLE), orig_out_mode);
#else
    tcsetattr(STDIN_FILENO, TCSAFLUSH, &orig_termios);
#endif
}

int32_t tty_read_key() {
#ifdef _WIN32
    int c = _getch();
    if (c == 0 || c == 224) {
        int ext = _getch();
        if (ext == 72) return 1000; // Up
        if (ext == 80) return 1001; // Down
        if (ext == 75) return 1002; // Left
        if (ext == 77) return 1003; // Right
        if (ext == 83) return 1004; // Delete
        return 0;
    }
    return c;
#else
    char c;
    if (read(STDIN_FILENO, &c, 1) != 1) return 0;
    if (c == '\x1b') {
        char seq[2];
        if (read(STDIN_FILENO, &seq[0], 1) != 1) return 27;
        if (read(STDIN_FILENO, &seq[1], 1) != 1) return 27;
        if (seq[0] == '[') {
            if (seq[1] == 'A') return 1000; // Up
            if (seq[1] == 'B') return 1001; // Down
            if (seq[1] == 'D') return 1002; // Left
            if (seq[1] == 'C') return 1003; // Right
        }
        return 27;
    }
    return static_cast<unsigned char>(c);
#endif
}

int32_t tty_rows() {
#ifdef _WIN32
    CONSOLE_SCREEN_BUFFER_INFO csbi;
    if (GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &csbi))
        return csbi.srWindow.Bottom - csbi.srWindow.Top + 1;
    return 24;
#else
    struct winsize ws;
    if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == 0 && ws.ws_row > 0)
        return ws.ws_row;
    return 24;
#endif
}

int32_t tty_cols() {
#ifdef _WIN32
    CONSOLE_SCREEN_BUFFER_INFO csbi;
    if (GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &csbi))
        return csbi.srWindow.Right - csbi.srWindow.Left + 1;
    return 80;
#else
    struct winsize ws;
    if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0)
        return ws.ws_col;
    return 80;
#endif
}

}
