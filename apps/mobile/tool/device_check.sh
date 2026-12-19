#!/usr/bin/env bash
# Runs the integration tests on one device (from apps/mobile):
#   bash tool/device_check.sh <device id>
# Reports and screenshots land in build/device_check/<test>/.
set -u
device="$1"
failed=0
rm -rf build/device_check
if [[ "$device" == emulator-* ]]; then
  # Every install resets the permission, so keep granting it.
  (while true; do
    adb -s "$device" shell pm grant com.guneslabs.hayalo android.permission.CAMERA > /dev/null 2>&1
    sleep 1
  done) &
  trap "kill $!" EXIT
fi
for name in come_alive clip smoke; do
  echo "::group::$name"
  rm -rf build/integration
  mkdir -p "build/device_check/$name"
  # A drive that cannot reach the app would wait for hours (macOS has no
  # `timeout`).
  if perl -e 'alarm shift; exec @ARGV' 1500 flutter drive --driver=test_driver/integration_test.dart \
      --target="integration_test/${name}_test.dart" -d "$device" 2>&1 \
      | tee "build/device_check/$name/log.txt"; [[ ${PIPESTATUS[0]} -eq 0 ]]; then
    result=passed
  else
    result=FAILED
    failed=1
    if [[ "$device" == emulator-* ]]; then
      adb -s "$device" logcat -d -t 400 > "build/device_check/$name/logcat.txt" 2>&1
      grep -E "FATAL|AndroidRuntime|F/libc|flutter" "build/device_check/$name/logcat.txt" | tail -60
    fi
  fi
  cp build/integration/* "build/device_check/$name/" 2> /dev/null
  echo "::endgroup::"
  echo "$name: $result"
done
exit $failed
