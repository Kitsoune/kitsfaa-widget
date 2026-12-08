#Requires AutoHotkey v2.0

class TitleMatch {
    static Block := 3
    static Threshold := 0.70
    static Mask := ""

    static Load(path) {
        grab := ScreenGrab.FromFile(path)
        cells := []
        Loop grab.h {
            y := A_Index - 1
            Loop grab.w
                cells.Push((grab.Pixel(A_Index - 1, y) & 0xFF) > 127 ? 1 : 0)
        }
        this.Mask := {w: grab.w, h: grab.h, cells: cells}
        return this.Mask
    }

    static Region(W, H) {
        s := Min(W / 1920, H / 1080)
        return {x: Integer(W / 2 - 240 * s), y: Integer(50 * s), w: Integer(480 * s), h: Integer(75 * s), s: s}
    }

    static Pooled(grab) {
        k := this.Block
        pw := grab.w // k, ph := grab.h // k
        out := []
        Loop ph {
            by := (A_Index - 1) * k
            Loop pw {
                bx := (A_Index - 1) * k, dark := 0
                Loop k {
                    yy := by + A_Index - 1
                    Loop k
                        dark += Max(grab.Pixel(bx + A_Index - 1, yy) >> 16 & 0xFF, grab.Pixel(bx + A_Index - 1, yy) >> 8 & 0xFF, grab.Pixel(bx + A_Index - 1, yy) & 0xFF) < 60
                }
                out.Push(dark / (k * k))
            }
        }
        return {w: pw, h: ph, cells: out}
    }

    static ScaledTemplate(tw, th) {
        m := this.Mask, k := this.Block
        pw := tw // k, ph := th // k
        out := []
        Loop ph {
            by := (A_Index - 1) * k
            Loop pw {
                bx := (A_Index - 1) * k, sum := 0
                Loop k {
                    sy := Min(m.h - 1, ((by + A_Index - 1) * m.h) // th)
                    Loop k
                        sum += m.cells[sy * m.w + Min(m.w - 1, ((bx + A_Index - 1) * m.w) // tw) + 1]
                }
                out.Push(sum / (k * k))
            }
        }
        return {w: pw, h: ph, cells: out}
    }

    static ScoreRegion(grab, s) {
        if !IsObject(this.Mask)
            return 0
        region := this.Pooled(grab)
        best := 0
        for f in [0.9, 1.0, 1.1] {
            tpl := this.ScaledTemplate(Integer(this.Mask.w * s * f), Integer(this.Mask.h * s * f))
            n := tpl.w * tpl.h
            if (!n || tpl.w > region.w || tpl.h > region.h)
                continue
            mean := 0
            for v in tpl.cells
                mean += v
            mean /= n
            centred := [], tnorm := 0
            for v in tpl.cells
                centred.Push(v - mean), tnorm += (v - mean) ** 2
            if (tnorm <= 0)
                continue
            tnorm := Sqrt(tnorm)
            midX := (region.w - tpl.w) // 2
            x0 := Max(0, midX - 12), x1 := Min(region.w - tpl.w, midX + 12)
            oy := 0
            while (oy <= region.h - tpl.h) {
                ox := x0
                while (ox <= x1) {
                    dot := 0, sum := 0, sumSq := 0, i := 0
                    Loop tpl.h {
                        row := (oy + A_Index - 1) * region.w + ox
                        Loop tpl.w {
                            v := region.cells[row + A_Index]
                            dot += centred[++i] * v, sum += v, sumSq += v * v
                        }
                    }
                    var := sumSq - sum * sum / n
                    if (var > 0)
                        best := Max(best, dot / (tnorm * Sqrt(var)))
                    ox++
                }
                oy++
            }
        }
        return best
    }
}
