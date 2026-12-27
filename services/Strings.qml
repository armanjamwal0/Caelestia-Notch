pragma Singleton
import Quickshell

Singleton {
    function bytes(n) {
        const i = Math.min(4, Math.floor(Math.log2(Math.max(1, n)) / 10));
        return (n / Math.pow(1024, i)).toFixed(i ? 1 : 0) + " " + ["B", "KiB", "MiB", "GiB", "TiB"][i];
    }
    function percentOne(p) {
        return (p * 100).toFixed(1) + "%";
    }
}
