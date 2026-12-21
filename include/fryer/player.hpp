#pragma once
#include "fryer/runtime.hpp"

namespace fryer {
// Recipes, track arrays and parameter names must outlive their instances.
// Instances are presentation-only; accepted events are visited in insertion order.
struct Instance {
    Recipe recipe;
    Tick start;
    Point anchor;
    std::uint32_t seed;
    Bindings bindings;
};
class Player {
public:
    static constexpr unsigned capacity = 64;
    bool advance(Tick now);
    bool emit(Recipe recipe, Tick now, Point anchor, std::uint32_t seed, const Bindings& bindings = {});
    void clear() { count_=0; }
    Tick now() const { return now_; }
    unsigned size() const { return count_; }
    std::span<const Instance> instances() const { return {instances_.data(),count_}; }
    template<class Visit>
    void visit(Settings settings, Visit&& visit_frame) const {
        for(const auto& i:instances()) visit_frame(i,sample(i.recipe,now_-i.start,i.seed,settings,i.bindings));
    }
private:
    std::array<Instance,capacity> instances_{};
    Tick now_ = 0;
    unsigned count_ = 0;
};
}
