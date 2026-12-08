#Requires AutoHotkey v2.0

class ScreenGrab {
    __New(w, h) {
        this.x := 0, this.y := 0, this.w := w, this.h := h
        this.buf := Buffer(Max(1, w * h * 4), 0)
    }

    static Capture(x, y, w, h) {
        grab := ScreenGrab(w, h)
        grab.x := x, grab.y := y
        hdcScreen := DllCall("GetDC", "ptr", 0, "ptr")
        hdcMem := DllCall("CreateCompatibleDC", "ptr", hdcScreen, "ptr")
        hbm := DllCall("CreateCompatibleBitmap", "ptr", hdcScreen, "int", w, "int", h, "ptr")
        old := DllCall("SelectObject", "ptr", hdcMem, "ptr", hbm, "ptr")
        DllCall("BitBlt", "ptr", hdcMem, "int", 0, "int", 0, "int", w, "int", h, "ptr", hdcScreen, "int", x, "int", y, "uint", 0x00CC0020)
        DllCall("SelectObject", "ptr", hdcMem, "ptr", old)
        bi := ScreenGrab.BitmapInfo(w, h)
        lines := DllCall("GetDIBits", "ptr", hdcMem, "ptr", hbm, "uint", 0, "uint", h, "ptr", grab.buf, "ptr", bi, "uint", 0, "int")
        DllCall("DeleteObject", "ptr", hbm)
        DllCall("DeleteDC", "ptr", hdcMem)
        DllCall("ReleaseDC", "ptr", 0, "ptr", hdcScreen)
        if (lines != h)
            throw Error("Screen capture failed (" lines "/" h " lines)")
        return grab
    }

    static CaptureWindow(hwnd) {
        rect := Buffer(16, 0)
        DllCall("GetClientRect", "ptr", hwnd, "ptr", rect)
        w := NumGet(rect, 8, "int"), h := NumGet(rect, 12, "int")
        if (w < 1 || h < 1)
            throw Error("Window has no client area")
        grab := ScreenGrab(w, h)
        hdc := DllCall("GetDC", "ptr", hwnd, "ptr")
        mdc := DllCall("CreateCompatibleDC", "ptr", hdc, "ptr")
        hbm := DllCall("CreateCompatibleBitmap", "ptr", hdc, "int", w, "int", h, "ptr")
        old := DllCall("SelectObject", "ptr", mdc, "ptr", hbm, "ptr")
        ok := DllCall("PrintWindow", "ptr", hwnd, "ptr", mdc, "uint", 3)
        DllCall("SelectObject", "ptr", mdc, "ptr", old)
        lines := DllCall("GetDIBits", "ptr", mdc, "ptr", hbm, "uint", 0, "uint", h, "ptr", grab.buf, "ptr", ScreenGrab.BitmapInfo(w, h), "uint", 0, "int")
        DllCall("DeleteObject", "ptr", hbm)
        DllCall("DeleteDC", "ptr", mdc)
        DllCall("ReleaseDC", "ptr", hwnd, "ptr", hdc)
        if (!ok || lines != h)
            throw Error("Window capture failed")
        return grab
    }

    SaveJpeg(path, quality := 70) {
        static token := 0
        if !token {
            DllCall("LoadLibrary", "str", "gdiplus", "ptr")
            si := Buffer(24, 0)
            NumPut("uint", 1, si)
            DllCall("gdiplus\GdiplusStartup", "ptr*", &token, "ptr", si, "ptr", 0)
        }
        DllCall("gdiplus\GdipCreateBitmapFromScan0", "int", this.w, "int", this.h, "int", this.w * 4, "int", 0x22009, "ptr", this.buf, "ptr*", &bmp := 0)
        clsid := Buffer(16)
        DllCall("ole32\CLSIDFromString", "wstr", "{557CF401-1A04-11D3-9A73-0000F81EF32E}", "ptr", clsid)
        params := Buffer(8 + 24 + A_PtrSize, 0)
        NumPut("uint", 1, params, 0)
        DllCall("ole32\CLSIDFromString", "wstr", "{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", "ptr", params.Ptr + A_PtrSize)
        NumPut("uint", 1, params, A_PtrSize + 16), NumPut("uint", 4, params, A_PtrSize + 20)
        q := Buffer(4), NumPut("uint", quality, q)
        NumPut("ptr", q.Ptr, params, A_PtrSize + 24)
        status := DllCall("gdiplus\GdipSaveImageToFile", "ptr", bmp, "wstr", path, "ptr", clsid, "ptr", params)
        DllCall("gdiplus\GdipDisposeImage", "ptr", bmp)
        return status = 0
    }

    static FromFile(path) {
        static token := 0
        if !token {
            DllCall("LoadLibrary", "str", "gdiplus", "ptr")
            si := Buffer(24, 0)
            NumPut("uint", 1, si)
            DllCall("gdiplus\GdiplusStartup", "ptr*", &token, "ptr", si, "ptr", 0)
        }
        if DllCall("gdiplus\GdipCreateBitmapFromFile", "wstr", path, "ptr*", &bmp := 0)
            throw Error("Cannot open image: " path)
        DllCall("gdiplus\GdipGetImageWidth", "ptr", bmp, "uint*", &w := 0)
        DllCall("gdiplus\GdipGetImageHeight", "ptr", bmp, "uint*", &h := 0)
        grab := ScreenGrab(w, h)
        rect := Buffer(16, 0)
        NumPut("int", w, rect, 8), NumPut("int", h, rect, 12)
        data := Buffer(16 + 2 * A_PtrSize, 0)
        DllCall("gdiplus\GdipBitmapLockBits", "ptr", bmp, "ptr", rect, "uint", 1, "int", 0x26200A, "ptr", data)
        stride := NumGet(data, 8, "int"), scan0 := NumGet(data, 16, "ptr")
        Loop h
            DllCall("RtlMoveMemory", "ptr", grab.buf.Ptr + (A_Index - 1) * w * 4, "ptr", scan0 + (A_Index - 1) * stride, "uptr", w * 4)
        DllCall("gdiplus\GdipBitmapUnlockBits", "ptr", bmp, "ptr", data)
        DllCall("gdiplus\GdipDisposeImage", "ptr", bmp)
        return grab
    }

    static BitmapInfo(w, h) {
        bi := Buffer(40, 0)
        NumPut("uint", 40, bi, 0), NumPut("int", w, bi, 4), NumPut("int", -h, bi, 8)
        NumPut("ushort", 1, bi, 12), NumPut("ushort", 32, bi, 14)
        return bi
    }

    Pixel(x, y) => NumGet(this.buf, (y * this.w + x) << 2, "uint") & 0xFFFFFF

    Crop(x, y, w, h) {
        x := Max(0, Min(x, this.w - 1)), y := Max(0, Min(y, this.h - 1))
        w := Min(w, this.w - x), h := Min(h, this.h - y)
        out := ScreenGrab(w, h)
        out.x := this.x + x, out.y := this.y + y
        Loop h
            DllCall("RtlMoveMemory", "ptr", out.buf.Ptr + (A_Index - 1) * w * 4, "ptr", this.buf.Ptr + ((y + A_Index - 1) * this.w + x) * 4, "uptr", w * 4)
        return out
    }

    GreenText() {
        out := ScreenGrab(this.w, this.h)
        Loop this.w * this.h {
            c := NumGet(this.buf, (A_Index - 1) << 2, "uint")
            r := (c >> 16) & 0xFF, b := c & 0xFF
            ink := r < 110 && b < 110 ? Max(0, Min(255, (((c >> 8) & 0xFF) - Max(r, b) - 60) * 255 // 90)) : 0
            NumPut("uint", 0xFFFFFF - ink * 0x010101, out.buf, (A_Index - 1) << 2)
        }
        return out
    }

    ToBitmap() {
        bitmap := DllCall("CreateDIBSection", "ptr", 0, "ptr", ScreenGrab.BitmapInfo(this.w, this.h), "uint", 0, "ptr*", &bits := 0, "ptr", 0, "uint", 0, "ptr")
        if !bitmap
            throw Error("Cannot create a bitmap")
        DllCall("RtlMoveMemory", "ptr", bits, "ptr", this.buf, "uptr", this.w * this.h * 4)
        return bitmap
    }

    IsBlack() {
        for c in this.Fingerprint(12, 4)
            if c
                return false
        return true
    }

    Fingerprint(cols := 10, rows := 4) {
        out := []
        Loop rows {
            py := Integer((A_Index - 0.5) * this.h / rows)
            Loop cols
                out.Push(this.Pixel(Integer((A_Index - 0.5) * this.w / cols), py))
        }
        return out
    }

    static SameFingerprint(a, b, tolerance := 30, maxChanged := 0.1) {
        if (!IsObject(a) || !IsObject(b) || a.Length != b.Length || !a.Length)
            return false
        changed := 0
        for i, c in a {
            d := b[i]
            if (Abs(((c >> 16) & 0xFF) - ((d >> 16) & 0xFF)) > tolerance
                || Abs(((c >> 8) & 0xFF) - ((d >> 8) & 0xFF)) > tolerance
                || Abs((c & 0xFF) - (d & 0xFF)) > tolerance)
                changed++
        }
        return changed <= a.Length * maxChanged
    }
}
