"""Observe keyboard LEDs without accessing input events."""
import glob, json, select, time

poll = select.poll()
groups = []
for kind in ('capslock', 'numlock'):
    files = []
    for path in glob.glob('/sys/class/leds/*::' + kind + '/brightness'):
        try:
            led = open(path, 'rb', buffering=0)
        except OSError:
            continue
        files.append(led)
        poll.register(led, select.POLLPRI)
    groups.append(files)

def active(led):
    led.seek(0)
    return int(led.read()) > 0

previous = None
while any(groups):
    state = [any(list(map(active, group))) for group in groups]
    if state != previous:
        print(json.dumps(state), flush=True)
        previous = state
    # Many input LED drivers do not issue sysfs notifications.
    poll.poll(850)
    time.sleep(.05)
