pragma Singleton

import QtQuick

QtObject {
    property QtObject color: QtObject {
        readonly property color transparent: 'transparent'

        readonly property color textPrimary: '#FAFAFA'
        readonly property color textSecondary: '#E4E4E7'
        readonly property color textTertiary: '#AAB2D3'
        readonly property color textQuaternary: '#8E98BD'
        readonly property color textInverted: '#09090B'
        readonly property color textAccent: '#C49AFF'
        readonly property color textInfoInverse: '#0369A1'
        readonly property color textStaticWhite: '#FFFFFF'

        readonly property color bgBase: '#0E1125'
        readonly property color bgSurface: '#171B34'
        readonly property color bgSurfaceAlt: '#181D38'
        readonly property color bgSheet: '#2C3356'
        readonly property color bgPanel: '#39416B'
        readonly property color bgPanelAlt: '#505983'
        readonly property color bgOverlay: '#8009090B'
        readonly property color bgStateLayer: '#14FAFAFA'
        readonly property color bgStateLayerPressed: '#1AFAFAFA'
        readonly property color bgStateLayerAccent: '#14C49AFF'
        readonly property color bgSurfaceInverse: '#E4E4E7'
        readonly property color bgSurfaceInverseAlt: '#D4D4D8'
        readonly property color bgControlTrack: '#181D38'
        readonly property color bgField: '#181D38'
        readonly property color bgSelected: '#181D38'
        readonly property color bgAccentSubtle: '#4D8245DF'
        readonly property color bgStaticWhite: '#FFFFFF'

        readonly property color bgAction: '#E4E4E7'
        readonly property color bgActionHover: '#D4D4D8'
        readonly property color bgActionPress: '#AAB2D3'

        readonly property color borderFaint: '#2C3356'
        readonly property color borderSoft: '#39416B'
        readonly property color borderMedium: '#505983'
        readonly property color borderBold: '#AAB2D3'
        readonly property color borderEmphasis: '#E4E4E7'
        readonly property color borderAccent: '#C49AFF'
        readonly property color borderField: '#505983'
        readonly property color borderFocus: '#E4E4E7'

        readonly property color accentLight: '#C49AFF'
        readonly property color accentDefault: '#A873FF'
        readonly property color accentDark: '#8245DF'
        readonly property color accentDeep: '#48287B'

        readonly property color statusDestructive: '#F87171'
        readonly property color statusWarning: '#EAB308'
        readonly property color statusSuccess: '#4ADE80'

        readonly property color promoRecommendation: '#A78BFA'
        readonly property color promoUpdate: '#38BDF8'
        readonly property color promoOverlay: '#148B5CF6'
        readonly property color promoPink: '#DB2777'
        readonly property color promoPinkDeep: '#9D174D'

        readonly property color iconDefault: '#E4E4E7'
        readonly property color iconSecondary: '#AAB2D3'
        readonly property color iconTertiary: '#39416B'
        readonly property color iconInverted: '#09090B'

        readonly property color shadowLayer1: '#26000000'
        readonly property color shadowLayer2: '#4D000000'
        readonly property color connectSurface: '#231844'
        readonly property color connectGlow: '#894CFF'
        readonly property color connectRing: '#E8D6FF'
        readonly property color shadowGlow: '#9D63FF'
    }
}
