#Requires AutoHotkey v2.0

class DisconnectDialog {
    static IsGrey(c) {
        r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
        return Abs(r - 57) <= 3 && Abs(g - 59) <= 3 && Abs(b - 61) <= 3
    }

    static IsWhite(c) => ((c >> 16) & 0xFF) >= 245 && ((c >> 8) & 0xFF) >= 245 && (c & 0xFF) >= 245

    static FindReconnect(grab) {
        W := grab.w, H := grab.h
        if (W < 300 || H < 200)
            return ""
        y := Integer(H * 0.15), yEnd := Integer(H * 0.85)
        while (y < yEnd) {
            band := this.LongestGreyRun(grab, y)
            if (band.w >= 200 && Abs(band.x + band.w / 2 - W / 2) <= W * 0.05)
                if (btn := this.CheckBox(grab, band, y))
                    return btn
            y += 6
        }
        return ""
    }

    static LongestGreyRun(grab, y) {
        best := {x: 0, w: 0}, start := -1, last := -1, misses := 0
        x := Integer(grab.w * 0.1), xEnd := Integer(grab.w * 0.9)
        while (x <= xEnd) {
            if this.IsGrey(grab.Pixel(x, y)) {
                if (start < 0)
                    start := x
                last := x, misses := 0
            } else if (start >= 0 && ++misses > 4) {
                if (last - start > best.w)
                    best := {x: start, w: last - start}
                start := -1, misses := 0
            }
            x += 3
        }
        if (start >= 0 && last - start > best.w)
            best := {x: start, w: last - start}
        return best
    }

    static VerticalEdge(grab, x, y, dir) {
        edge := y, gap := 0
        while (y + dir >= 0 && y + dir < grab.h && gap <= 4) {
            y += dir
            if this.IsGrey(grab.Pixel(x, y))
                edge := y, gap := 0
            else
                gap++
        }
        return edge
    }

    static CheckBox(grab, band, y) {
        col := band.x + 6
        top := this.VerticalEdge(grab, col, y, -1)
        bottom := this.VerticalEdge(grab, col, y, 1)
        w := band.w, h := bottom - top + 1
        if (h < 80 || w / h < 1.25 || w / h > 1.9)
            return ""
        row := top + Integer(h * 0.74)
        while (row <= top + Integer(h * 0.94)) {
            start := -1, last := -1
            x := band.x + Integer(w * 0.5)
            while (x <= band.x + w) {
                if this.IsWhite(grab.Pixel(x, row)) {
                    if (start < 0)
                        start := x
                    last := x
                } else if (start >= 0 && x - last > 4) {
                    break
                }
                x += 2
            }
            bw := last - start
            cx := (start + last) // 2
            if (start >= 0 && bw >= w * 0.3 && bw <= w * 0.55 && (cx - band.x) / w >= 0.62 && (cx - band.x) / w <= 0.85) {
                edgeX := start + 4, btop := row, bbottom := row
                while (btop > top && this.IsWhite(grab.Pixel(edgeX, btop - 1)))
                    btop--
                while (bbottom < bottom && this.IsWhite(grab.Pixel(edgeX, bbottom + 1)))
                    bbottom++
                bh := bbottom - btop + 1
                if (bh >= h * 0.09 && bh <= h * 0.2 && bw / bh >= 3 && bw / bh <= 8)
                    return {x: cx, y: (btop + bbottom) // 2, box: {x: band.x, y: top, w: w, h: h}}
            }
            row += 3
        }
        return ""
    }
}
