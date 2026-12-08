#Requires AutoHotkey v2.0

class RobloxLogWatcher {
    static ReadCap := 4 * 1024 * 1024

    __New(folder := "") {
        this.folder := folder != "" ? folder : EnvGet("LOCALAPPDATA") "\Roblox\logs"
        this.file := "", this.pos := 0
        this.state := "", this.since := "", this.placeId := "", this.reason := "", this.leftAt := ""
    }

    NewestLog() {
        newest := "", newestTime := 0
        try {
            Loop Files this.folder "\*_Player_*.log" {
                if InStr(A_LoopFileName, "CrashHandler")
                    continue
                if (A_LoopFileTimeModified > newestTime)
                    newest := A_LoopFileFullPath, newestTime := A_LoopFileTimeModified
            }
        }
        return newest
    }

    Poll() {
        newest := this.NewestLog()
        if (newest = "")
            return false
        if (newest != this.file) {
            this.file := newest, this.pos := 0
            this.state := "starting", this.since := A_NowUTC, this.reason := "", this.leftAt := ""
        }
        try {
            f := FileOpen(newest, "r")
            size := f.Length
            if (size < this.pos)
                this.pos := 0
            if (size = this.pos) {
                f.Close()
                return true
            }
            start := this.pos = 0 ? Max(0, size - RobloxLogWatcher.ReadCap) : this.pos
            f.Pos := start
            buf := Buffer(size - start)
            got := f.RawRead(buf, size - start)
            f.Close()
        } catch
            return false
        text := StrGet(buf, got, "UTF-8")
        cut := InStr(text, "`n", , -1)
        if !cut
            return true
        this.pos := start + StrPut(SubStr(text, 1, cut), "UTF-8") - 1
        this.Feed(SubStr(text, 1, cut))
        return true
    }

    Feed(text) {
        Loop Parse text, "`n", "`r" {
            line := A_LoopField
            if (line = "")
                continue
            stamp := RegExMatch(line, "^(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)", &t) ? t[1] t[2] t[3] t[4] t[5] t[6] : A_NowUTC
            if InStr(line, "! Joining game") {
                if RegExMatch(line, "place (\d+)", &m)
                    this.placeId := m[1]
                this.Set("joining", stamp)
            } else if (InStr(line, "Report game_join_loadtime") || InStr(line, "Entered play session")) {
                if RegExMatch(line, "placeid:(\d+)", &m)
                    this.placeId := m[1]
                this.Set("in", stamp)
            } else if (InStr(line, "leaveUGCGameInternal") || InStr(line, "Entered app session")) {
                this.leftAt := stamp
                this.Set("left", stamp)
            } else if (InStr(line, "Lost connection with reason") || InStr(line, "Disconnection Notification") || InStr(line, "Connection lost")) {
                if RegExMatch(line, "i)(?:reason|error code)\s*:?\s*(\d{3})", &m)
                    this.reason := m[1]
                if (this.state != "left")
                    this.Set("disconnected", stamp)
            } else if InStr(line, "Time to disconnect replication data") {
                if (this.state = "in" || this.state = "joining")
                    if (this.leftAt = "" || Abs(DateDiff(stamp, this.leftAt, "Seconds")) > 15)
                        this.Set("disconnected", stamp)
            }
        }
    }

    Set(state, stamp) {
        if (state != this.state)
            this.state := state, this.since := stamp
        if (state = "in" || state = "joining")
            this.reason := ""
    }

    Age() => this.since = "" ? 0 : Max(0, DateDiff(A_NowUTC, this.since, "Seconds"))

    Describe() {
        switch this.state {
            case "in": return "in game for " this.Age() " s"
            case "joining": return "joining a server"
            case "left": return "left the game (by hand)"
            case "disconnected": return "DISCONNECTED " (this.reason != "" ? "(error " this.reason ") " : "") this.Age() " s ago"
            case "starting": return "Roblox is starting"
        }
        return "no Roblox log found"
    }
}
