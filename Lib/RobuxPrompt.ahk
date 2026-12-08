#Requires AutoHotkey v2.0

class RobuxPrompt {
    static Step := 5

    static IsBlue(c) {
        r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
        return b >= 110 && b - r >= 70 && b - g >= 50 && r <= 110
    }

    static IsPanel(c) {
        r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
        hi := Max(r, g, b)
        return hi <= 58 && hi - Min(r, g, b) <= 14
    }

    static Find(grab) {
        W := grab.w, H := grab.h
        if (W < 200 || H < 150)
            return ""
        step := this.Step
        x0 := Integer(W * 0.18), x1 := Integer(W * 0.82)
        y := Integer(H * 0.28), yEnd := Integer(H * 0.94)
        while (y < yEnd) {
            runStart := -1, runEnd := -1, misses := 0
            x := x0
            while (x <= x1) {
                if this.IsBlue(grab.Pixel(x, y)) {
                    if (runStart < 0)
                        runStart := x
                    runEnd := x, misses := 0
                } else if (runStart >= 0 && ++misses > 1) {
                    if (btn := this.CheckRun(grab, runStart, runEnd, y))
                        return btn
                    runStart := -1, misses := 0
                }
                x += step
            }
            if (runStart >= 0 && (btn := this.CheckRun(grab, runStart, runEnd, y)))
                return btn
            y += step
        }
        return ""
    }

    static CheckRun(grab, left, right, y) {
        W := grab.w, H := grab.h
        if (right - left < W * 0.12 || right - left > W * 0.5)
            return ""
        maxW := W * 0.5, maxH := H * 0.12
        while (left > 0 && right - left < maxW && this.IsBlue(grab.Pixel(left - 1, y)))
            left--
        while (right < W - 1 && right - left < maxW && this.IsBlue(grab.Pixel(right + 1, y)))
            right++
        cx := (left + right) // 2
        top := y, bottom := y
        while (top > 0 && bottom - top < maxH && this.IsBlue(grab.Pixel(cx, top - 1)))
            top--
        while (bottom < H - 1 && bottom - top < maxH && this.IsBlue(grab.Pixel(cx, bottom + 1)))
            bottom++
        bw := right - left + 1, bh := bottom - top + 1
        if (bw >= maxW || bh >= maxH)
            return ""
        if (bh < 10 || bw / bh < 5 || bw / bh > 16)
            return ""
        filled := 0, total := 0
        for ry in [top + bh // 4, top + bh // 2, bottom - bh // 4] {
            x := left
            while (x <= right) {
                filled += this.IsBlue(grab.Pixel(x, ry)), total++
                x += 4
            }
        }
        if (filled < total * 0.75)
            return ""
        above := this.PanelFraction(grab, left, right, top - Integer(bw * 0.25), top - 4)
        below := this.PanelFraction(grab, left, right, bottom + 2, bottom + Max(6, Integer(bw * 0.04)))
        if (above < 0.45 || below < 0.45)
            return ""
        return {x: left, y: top, w: bw, h: bh}
    }

    static PanelFraction(grab, x0, x1, y0, y1) {
        x0 := Max(0, x0), y0 := Max(0, y0), x1 := Min(grab.w - 1, x1), y1 := Min(grab.h - 1, y1)
        if (x1 <= x0 || y1 < y0)
            return 0
        hit := 0, total := 0
        y := y0
        while (y <= y1) {
            x := x0
            while (x <= x1) {
                hit += this.IsPanel(grab.Pixel(x, y)), total++
                x += 6
            }
            y += Max(1, (y1 - y0) // 6)
        }
        return total ? hit / total : 0
    }

    static CloseButton(grab, btn) {
        scale := btn.w / 416
        midY := btn.y + btn.h // 2
        right := btn.x + btn.w, x := right, gap := 0
        while (++x < grab.w && gap <= 4) {
            if this.IsPanel(grab.Pixel(x, midY))
                right := x, gap := 0
            else
                gap++
        }
        col := Max(0, right - Max(3, Integer(8 * scale)))
        top := btn.y - 1, gap := 0, y := btn.y - 1
        while (y > 0 && gap <= Max(3, Integer(5 * scale))) {
            if this.IsPanel(grab.Pixel(col, y))
                top := y, gap := 0
            else
                gap++
            y--
        }
        return {x: Integer(right - 31 * scale), y: Integer(top + 27.5 * scale)}
    }
}
