// Loads thousands of damaged .riv files, as a game would, and plays what still loads: none may hang or crash.
//     fuzz <file.riv> <first seed> <how many>       prints the seed before each file, so the last line names the culprit
#include "rive/animation/linear_animation_instance.hpp"
#include "rive/animation/state_machine_instance.hpp"
#include "rive/artboard.hpp"
#include "rive/file.hpp"
#include "utils/no_op_factory.hpp"

#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <random>
#include <unistd.h>
#include <vector>

int main(int, char** a)
{
    std::ifstream f(a[1], std::ios::binary);
    const std::vector<std::uint8_t> good((std::istreambuf_iterator<char>(f)), {});
    const int first = std::atoi(a[2]), n = std::atoi(a[3]);
    int loaded = 0;
    rive::NoOpFactory factory;
    for (int s = first; s < first + n; ++s)
    {
        alarm(5);   // a hang ends the program
        std::printf("%d\n", s);
        std::fflush(stdout);
        std::mt19937 r(static_cast<unsigned>(s));
        std::vector<std::uint8_t> b = good;
        // the font inside is most of the file: half of the time only what comes after it
        const std::size_t from = r() % 2 ? 60 : b.size() - std::min<std::size_t>(b.size() - 60, 2600);
        for (unsigned k = 1 + r() % 4; k; --k) b[from + r() % (b.size() - from)] = static_cast<std::uint8_t>(r());
        rive::ImportResult res;
        auto file = rive::File::import(b, &factory, &res);
        if (!file) continue;
        ++loaded;
        for (std::size_t i = 0; i < file->artboardCount(); ++i)
        {
            auto art = file->artboardAt(i);
            if (!art) continue;
            auto m = art->stateMachineAt(0);
            for (int k = 0; k < 5; ++k) { if (m) { m->pointerMove({50, 50}); m->advanceAndApply(.1f); } else art->advance(.1f); }
        }
    }
    std::printf("ok %d of %d loaded\n", loaded, n);
}
