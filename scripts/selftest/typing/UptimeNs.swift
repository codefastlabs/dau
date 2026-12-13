// Prints CLOCK_UPTIME_RAW in ns: the clock of the input method's diagnostics log (PerfLog.now,
// `at_ns` of a `drain` line). The wall-clock time of a `log show` line can differ from the
// shell's by several ms, too much to tell a drain asked for from one just before it.
//
// Usage: uptime-ns
import Darwin

print(clock_gettime_nsec_np(CLOCK_UPTIME_RAW))
