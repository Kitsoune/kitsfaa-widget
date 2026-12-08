#Requires AutoHotkey v2.0

class HotbarSlot {
    static IsBlue(c) {
        r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
        return b >= 135 && r <= 130 && g >= 75 && g <= 195 && b - r >= 55 && b - g >= 25
    }

    static Find(grab) {
        W := grab.w, H := grab.h
        if (W < 200 || H < 150)
            return ""
        x0 := Integer(W * 0.1), x1 := Integer(W * 0.9)
        y := H - Max(130, Integer(H * 0.14))
        while (y < H - 20) {
            left := -1, right := -1, misses := 0
            x := x0
            while (x <= x1) {
                if this.IsBlue(grab.Pixel(x, y)) {
                    if (left < 0)
                        left := x
                    right := x, misses := 0
                } else if (left >= 0 && ++misses > 1) {
                    if (slot := this.CheckOutline(grab, left, right, y))
                        return slot
                    left := -1, misses := 0
                }
                x += 4
            }
            y += 2
        }
        return ""
    }

    static CheckOutline(grab, left, right, top) {
        length := right - left
        if (length < 28 || length > grab.h * 0.13)
            return ""
        cx := (left + right) // 2
        bottom := top + Integer(length * 0.9)
        last := Min(grab.h - 1, top + Integer(length * 1.7))
        while (this.CountRow(grab, cx, bottom, length) < 6)
            if (++bottom > last)
                return ""
        side := bottom - top
        mid := top + side // 2
        if (!this.HasSide(grab, cx, mid, side, -1) || !this.HasSide(grab, cx, mid, side, 1))
            return ""
        inside := 0
        for fx in [-0.25, 0, 0.25]
            for fy in [-0.25, 0, 0.25]
                inside += this.BlueAt(grab, cx + Integer(side * fx), mid + Integer(side * fy))
        return inside > 4 ? "" : {x: cx, y: mid, size: side}
    }

    static CountRow(grab, cx, y, length) {
        count := 0
        Loop 7
            count += this.BlueAt(grab, cx + Integer(length * 0.12 * (A_Index - 4)), y)
        return count
    }

    static HasSide(grab, cx, mid, side, direction) {
        offset := Integer(side * 0.38)
        while (offset <= side * 0.65) {
            count := 0
            Loop 7
                count += this.BlueAt(grab, cx + direction * offset, mid + Integer(side * 0.1 * (A_Index - 4)))
            if (count >= 6)
                return true
            offset++
        }
        return false
    }

    static HasPrices(grab) {
        count := 0
        x0 := Integer(grab.w * 0.25), x1 := Integer(grab.w * 0.75)
        y := grab.h - Max(44, Integer(grab.h * 0.041))
        while (y < grab.h - 8) {
            x := x0
            while (x < x1) {
                if (this.IsPriceGreen(grab.Pixel(x, y)) && this.NearDark(grab, x, y) && ++count >= 8)
                    return true
                x += 2
            }
            y += 3
        }
        return false
    }

    static IsPriceGreen(c) => ((c >> 8) & 0xFF) >= 180 && ((c >> 16) & 0xFF) <= 110 && (c & 0xFF) <= 110

    static NearDark(grab, x, y) {
        for dx in [-4, -3, -2, -1, 1, 2, 3, 4] {
            c := grab.Pixel(x + dx, y)
            if (Max((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF) <= 70)
                return true
        }
        return false
    }

    static BlueAt(grab, x, y) => x >= 0 && x < grab.w && y >= 0 && y < grab.h && this.IsBlue(grab.Pixel(x, y))
}
