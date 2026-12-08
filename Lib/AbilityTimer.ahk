#Requires AutoHotkey v2.0

class AbilityTimer {
    static Cols := 6
    static Rows := 9
    static MaxDistance := 0.22
    static Digits := [
        "07DD80070070070059E3000FE2000FB4004B0700700B46B0029700",
        "025E7069DE70899E70111F70000E70000D70000E70000E70DEEEEE",
        "0DFEE28800B70000C70004E100BE100ED0006F1000E90000CEEDEB",
        "EEEEE020048D0007E8049EE00EEDE600048E00000CD106D809A600",
        "5000E0000AE0002EE0008EE007C8E04E72E0BD98E6EDEEEB0000D0",
        "BEEEEEB30000B30000CEEDD093111E00000E00000EC205D517A710",
        "000C3000FF000DB0006EA770DA7797E3001FD3000E0E00E000CC00",
        "CFEEEE0000E50005D0000A80003F1000B70002E00005E0000F0000",
        "0BDFF00F00890F00EB0DFFD00FECF0DC005FE2000E1E00D600AC00",
        "0CEDD06D00AAE0000EE0000E96006F2667D8006BE10007E000EB00"
    ]

    static Read(shot) {
        light := []
        light.Length := shot.w * shot.h
        Loop light.Length {
            c := NumGet(shot.buf, (A_Index - 1) << 2, "uint")
            light[A_Index] := Min((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF)
        }
        for threshold in [225, 215, 208] {
            glyphs := this.Glyphs(light, shot.w, shot.h, threshold)
            for left in glyphs {
                if !this.IsBracket(light, shot.w, threshold, left, 1)
                    continue
                tall := left.y2 - left.y1 + 1
                slack := Max(1, tall * 0.08)
                Loop glyphs.Length {
                    right := glyphs[glyphs.Length + 1 - A_Index]
                    if (right.x1 - left.x2 < tall * 0.4 || right.x1 - left.x2 > tall * 6 || Abs(right.y1 - left.y1) > slack
                        || Abs(right.y2 - left.y2) > slack || !this.IsBracket(light, shot.w, threshold, right, -1))
                        continue
                    found := this.Parse(this.TextBetween(light, shot.w, glyphs, left, right))
                    if IsObject(found)
                        return found
                }
            }
        }
        return ""
    }

    static Parse(text) {
        if (text = "?")
            return {ready: true, seconds: 0}
        if (text = "" || !RegExMatch(text, "^(?:(\d{1,2})m)?(?:(\d{1,2})s)?$", &m) || (m[2] != "" && Integer(m[2]) > 59))
            return ""
        return {ready: false, seconds: (m[1] = "" ? 0 : Integer(m[1]) * 60) + (m[2] = "" ? 0 : Integer(m[2]))}
    }

    static Glyphs(light, w, h, threshold) {
        todo := light.Clone(), glyphs := []
        Loop light.Length {
            if (todo[A_Index] < threshold)
                continue
            todo[A_Index] := 0
            stack := [A_Index]
            x1 := w, y1 := h, x2 := 0, y2 := 0
            while stack.Length {
                i := stack.Pop() - 1
                x := Mod(i, w), y := i // w
                x1 := Min(x1, x), x2 := Max(x2, x), y1 := Min(y1, y), y2 := Max(y2, y)
                Loop 3 {
                    ny := y + A_Index - 2
                    if (ny < 0 || ny >= h)
                        continue
                    Loop 3 {
                        nx := x + A_Index - 2
                        n := ny * w + nx + 1
                        if (nx >= 0 && nx < w && todo[n] >= threshold)
                            todo[n] := 0, stack.Push(n)
                    }
                }
            }
            if (y2 - y1 >= 3) {
                at := glyphs.Length + 1
                while (at > 1 && glyphs[at - 1].x1 > x1)
                    at--
                glyphs.InsertAt(at, {x1: x1, y1: y1, x2: x2, y2: y2})
            }
        }
        return glyphs
    }

    static IsBracket(light, w, threshold, g, side) {
        wide := g.x2 - g.x1 + 1, tall := g.y2 - g.y1 + 1
        if (tall < 8 || wide < 2 || wide > tall * 0.45)
            return false
        back := side > 0 ? g.x1 : g.x2, open := side > 0 ? g.x2 : g.x1
        backLit := 0, openLit := 0
        Loop tall {
            row := (g.y1 + A_Index - 1) * w + 1
            backLit += light[row + back] >= threshold || light[row + back + side] >= threshold
            openLit += light[row + open] >= threshold
        }
        return backLit >= tall - 1 && openLit <= tall * 0.35
    }

    static TextBetween(light, w, glyphs, left, right) {
        tall := left.y2 - left.y1 + 1
        baseline := left.y2 - tall * 2 / 13
        text := ""
        for g in glyphs {
            if (g.x1 <= left.x2 || g.x2 >= right.x1 || g.y1 < left.y1 - 1 || Abs(g.y2 - baseline) > Max(2, tall * 0.15))
                continue
            wide := g.x2 - g.x1 + 1, high := g.y2 - g.y1 + 1
            text .= high >= tall * 0.6 ? this.Digit(light, w, g) : wide >= high ? "m" : "s"
        }
        return text
    }

    static Digit(light, w, g) {
        wide := g.x2 - g.x1 + 1, high := g.y2 - g.y1 + 1
        cells := []
        Loop this.Rows {
            row := A_Index - 1
            Loop this.Cols {
                col := A_Index - 1, sum := 0
                for b in [0.25, 0.75]
                    for a in [0.25, 0.75]
                        sum += Max(0, Min(65, light[(g.y1 + Floor((row + b) * high / this.Rows)) * w + g.x1 + Floor((col + a) * wide / this.Cols) + 1] - 190))
                cells.Push(sum / 260)
            }
        }
        best := this.MaxDistance, digit := "?"
        for i, template in this.Digits {
            distance := 0
            for j, cell in cells
                distance += Abs(cell - Integer("0x" SubStr(template, j, 1)) / 15)
            distance /= cells.Length
            if (distance < best)
                best := distance, digit := i - 1
        }
        return digit
    }
}
