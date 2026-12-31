// Build tool, run on the build computer (64-bit ARM, little endian): writes
// the default network as the Android engines hold it in memory, so they can
// map it instead of unpacking their own 109 MB copy. See net_image.S.
#include <iostream>
#include <memory>

#include "evaluate.h"
#include "nnue/network.h"

int main(int argc, char* argv[]) {
    using namespace Stockfish::Eval::NNUE;
    if (argc != 3)
        return 2;
    auto     network = std::make_unique<Network>();
    EvalFile file{std::nullopt, ""};
    network->load({}, {}, file);
    if (!file.current.has_value() || !network->write_image(argv[1], argv[2])) {
        std::cerr << "network image not written\n";
        return 1;
    }
    std::cout << sizeof(Network) << " bytes, content " << network->get_content_hash() << '\n';
    return 0;
}
