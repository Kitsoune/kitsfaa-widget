#Requires AutoHotkey v2.0

class MenuCross {
    static IsRed(c) {
        r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
        return r >= 150 && g <= 125 && b <= 125 && r - g >= 90 && r - b >= 90
    }

    static IsWhite(c) => Min((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF) >= 195

    static Find(grab) {
        W := grab.w, H := grab.h
        if (W < 300 || H < 200)
            return ""
        x0 := Integer(W * 0.5), x1 := Integer(W * 0.92)
        y := Integer(H * 0.06), yEnd := Integer(H * 0.4)
        while (y < yEnd) {
            left := -1
            x := x0
            while (x <= x1) {
                if this.IsRed(grab.Pixel(x, y)) {
                    if (left < 0)
                        left := x
                } else if (left >= 0) {
                    if (x - left >= 12 && x - left <= 110 && cross := this.CheckButton(grab, left, x - 3, y))
                        return cross
                    left := -1
                }
                x += 3
            }
            y += 2
        }
        return ""
    }

    static CheckButton(grab, left, right, y) {
        while (left > 0 && this.RedAt(grab, left - 1, y))
            left--
        while (this.RedAt(grab, right + 1, y))
            right++
        side := right - left + 1
        if (side < 16 || side > 100)
            return ""
        column := left + side // 5, top := y
        while (y - top < side && this.RedAt(grab, column, top - 1))
            top--
        if (y - top > side * 0.3)
            return ""
        for fy in [0.08, 0.92]
            if (this.RedShare(grab, left, top, side, 0.1, 0.9, fy, fy) < 0.8)
                return ""
        for fx in [0.08, 0.92]
            if (this.RedShare(grab, left, top, side, fx, fx, 0.1, 0.9) < 0.8)
                return ""
        corners := 0
        for spot in [[0.36, 0.37], [0.66, 0.37], [0.36, 0.69], [0.66, 0.69]]
            corners += this.WhiteNear(grab, left, top, side, spot*)
        if (corners < 4 || !this.WhiteNear(grab, left, top, side, 0.51, 0.53))
            return ""
        for spot in [[0.51, 0.28], [0.51, 0.8], [0.22, 0.53], [0.8, 0.53]]
            if this.IsWhite(grab.Pixel(left + Integer(side * spot[1]), top + Integer(side * spot[2])))
                return ""
        return {x: left + side // 2, y: top + side // 2, size: side}
    }

    static RedAt(grab, x, y) => x >= 0 && x < grab.w && y >= 0 && y < grab.h && this.IsRed(grab.Pixel(x, y))

    static RedShare(grab, left, top, side, fx1, fx2, fy1, fy2) {
        red := 0
        Loop 11 {
            f := (A_Index - 1) / 10
            red += this.RedAt(grab, left + Integer(side * (fx1 + (fx2 - fx1) * f)), top + Integer(side * (fy1 + (fy2 - fy1) * f)))
        }
        return red / 11
    }

    static WhiteNear(grab, left, top, side, fx, fy) {
        reach := Max(1, Integer(side * 0.07))
        cx := left + Integer(side * fx), cy := top + Integer(side * fy)
        for dy in [-reach, 0, reach]
            for dx in [-reach, 0, reach]
                if this.IsWhite(grab.Pixel(Min(grab.w - 1, cx + dx), Min(grab.h - 1, cy + dy)))
                    return true
        return false
    }
}
