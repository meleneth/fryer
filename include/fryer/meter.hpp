#pragma once
#include "fryer/runtime.hpp"

namespace fryer {
// A presentation-only meter. The real fill changes immediately; trailing fill
// and recoil are sampled from data-only recipes. Never modifies game state.
struct MeterFrame {
    float fill{}, trail{};
    Frame effect{};
};
class Meter {
public:
    void reset(float value,Tick now);
    void update(float value,Tick now,Recipe damage,Recipe gain);
    [[nodiscard]] MeterFrame frame(Tick now,Settings settings={}) const;
private:
    bool initialized_=false;
    float value_{},from_{};
    Tick began_{},last_{};
    Recipe recipe_{};
    Bindings bindings_{};
    std::uint32_t seed_{};
};
}
