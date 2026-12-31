/*
  Stockfish, a UCI chess playing engine derived from Glaurung 2.1
  Copyright (C) 2004-2026 The Stockfish developers (see AUTHORS file)

  Stockfish is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  Stockfish is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

#include <iostream>
#include <memory>
#include <utility>

#include "attacks.h"
#include "misc.h"
#include "position.h"
#include "tune.h"
#include "uci.h"

#ifdef NEXA_DOTPROD_ENGINE
    #include <string>
    #include <sys/auxv.h>
    #include <unistd.h>

// Nexa Chess: this build runs on every 64-bit ARM phone. Where the processor
// has the dot product instructions, the faster engine next to this one takes
// over in the same process. If it cannot start, this one simply goes on.
static void start_dotprod_engine(char* argv[]) {
    constexpr unsigned long HwcapAsimdDp = 1UL << 20;
    if (!(getauxval(AT_HWCAP) & HwcapAsimdDp))
        return;
    char          self[4096];
    const ssize_t length = readlink("/proc/self/exe", self, sizeof(self));
    if (length <= 0 || length == ssize_t(sizeof(self)))
        return;
    std::string path(self, length);
    path.replace(path.rfind('/') + 1, std::string::npos, NEXA_DOTPROD_ENGINE);
    execv(path.c_str(), argv);
}
#endif

using namespace Stockfish;

#ifdef __EMSCRIPTEN__
UCIEngine* uciP; // Create a global pointer to the UCI object
    #ifndef __EMSCRIPTEN_SINGLE_THREADED__
        bool ready = false;
    #endif
#endif

#ifdef UNIVERSAL_BINARY
namespace Stockfish {

int main(int argc, char* argv[]);  // silence 'no previous declaration'

__attribute__((used)) // keep main alive
#endif

int main(int argc, char* argv[]) {
#ifdef NEXA_DOTPROD_ENGINE
    start_dotprod_engine(argv);
#endif
    std::cout << engine_info() << std::endl;

    Attacks::init();
    Position::init();

#ifndef __EMSCRIPTEN__
    auto cli = CommandLine(argc, argv);
    auto uci = std::make_unique<UCIEngine>(std::move(cli));

    Tune::init(uci->engine_options());

    uci->loop();
#else
    uciP = new UCIEngine(argc, argv); // initialize the UCI object
    Tune::init(uciP->engine_options());
    #ifndef __EMSCRIPTEN_SINGLE_THREADED__
        ready = true;
    #endif
#endif

    return 0;
}

#ifdef UNIVERSAL_BINARY
}  // namespace Stockfish

    #ifdef UNIVERSAL_NEEDS_MAIN_SHIM
int main(int argc, char* argv[]) { return Stockfish::main(argc, argv); }
    #endif
#endif

#ifdef __EMSCRIPTEN__
extern "C" void command(const char *cmd) {
    uciP->process_command(cmd);
}
    #ifndef __EMSCRIPTEN_SINGLE_THREADED__
    extern "C" bool isReady() {
        return ready;
    }
    #endif
#endif
