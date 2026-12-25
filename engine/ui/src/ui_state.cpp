// What the UI carries from one update() to the next (fa/runtime/snapshot.h). engine/runtime/tests/test_snapshot_members.cpp
// fails when UiSystem gets a member that is not listed here or there.
#include "fa/ui/ui.h"

namespace fa {

void UiSystem::copy_state_from(const UiSystem& other) {
    motion_ = other.motion_;
    autoSizes_ = other.autoSizes_;
    placed_ = other.placed_;
    focus_ = other.focus_;
    hover_ = other.hover_;
    press_ = other.press_;
    hoverFocused_ = other.hoverFocused_;
    prevHover_ = other.prevHover_;
    pressSurface_ = other.pressSurface_;
    focusCleared_ = other.focusCleared_;
    pointerOn_ = other.pointerOn_;
    pointerDown_ = other.pointerDown_;
    pointerPrevDown_ = other.pointerPrevDown_;
    pointerOverUi_ = other.pointerOverUi_;
    wheelConsumed_ = other.wheelConsumed_;
    pointerPos_ = other.pointerPos_;
    canvasStates_ = other.canvasStates_;
    canvasInput_ = other.canvasInput_;
    mouseCanvas_ = other.mouseCanvas_;
    kbFocus_ = other.kbFocus_;
    kbPressed_ = other.kbPressed_;
    kbHolds_ = other.kbHolds_;
    submitKey_ = other.submitKey_;
    scrollToFocus_ = other.scrollToFocus_;
    clock_ = other.clock_;
    caretStart_ = other.caretStart_;
    nav_ = other.nav_;
    backspace_ = other.backspace_;
    delete_ = other.delete_;
    fieldMemo_ = other.fieldMemo_;
    clickTime_ = other.clickTime_;
    clickField_ = other.clickField_;
    clickPos_ = other.clickPos_;
    clickCount_ = other.clickCount_;
    imeCaret_ = other.imeCaret_;
    imeCaretValid_ = other.imeCaretValid_;
    chartHover_ = other.chartHover_;
    chartHoverSeries_ = other.chartHoverSeries_;
    chartHoverIndex_ = other.chartHoverIndex_;
    viewDrag_ = other.viewDrag_;
    viewLast_ = other.viewLast_;
    drag_ = other.drag_;
    dragCand_ = other.dragCand_;
    dragCandFrom_ = other.dragCandFrom_;
    dropRules_ = other.dropRules_;
    worldDrop_ = other.worldDrop_;
    dragImage_ = other.dragImage_;
    lastDragPos_ = other.lastDragPos_;
    lastDragTarget_ = other.lastDragTarget_;
    lastDragAccepts_ = other.lastDragAccepts_;
    lastPointer_ = other.lastPointer_;
    manualAt_ = other.manualAt_;
    scriptTooltips_ = other.scriptTooltips_;
    worldTooltip_ = other.worldTooltip_;
    tooltipRest_ = other.tooltipRest_;
    tooltipDelay_ = other.tooltipDelay_;
    tooltipShown_ = other.tooltipShown_;
    tooltipManual_ = other.tooltipManual_;
    tooltipAnchor_ = other.tooltipAnchor_;
    tooltipTarget_ = other.tooltipTarget_;
    tooltipManualContent_ = other.tooltipManualContent_;
}

}  // namespace fa
