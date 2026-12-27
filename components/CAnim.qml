import QtQuick
import NotchCore
import qs.services

ColorAnimation {
    duration: PowerSaving.animations ? Tokens.anim.durations.expressiveSlowEffects : 0
    easing: Tokens.anim.expressiveSlowEffects
}
