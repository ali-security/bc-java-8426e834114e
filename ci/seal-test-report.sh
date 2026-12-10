#!/bin/sh
# Seal CI: print the JUnit XML results of this Travis job as its last output — one summary line
# per module, then every skipped test with its reason.
leg="$1"
echo "=================== SEAL TEST RESULTS (${leg}) ==================="
for m in core prov util pkix; do
  d="$m/build/test-results"
  [ -d "$d" ] || continue
  find "$d" -name 'TEST-*.xml' | xargs -r awk -v mod="$m" '
    /<testsuite /{
      n++
      if (match($0, / tests="[0-9]+"/))    t += substr($0, RSTART+8,  RLENGTH-9)
      if (match($0, / failures="[0-9]+"/)) f += substr($0, RSTART+11, RLENGTH-12)
      if (match($0, / errors="[0-9]+"/))   e += substr($0, RSTART+9,  RLENGTH-10)
      if (match($0, / skipped="[0-9]+"/))  s += substr($0, RSTART+10, RLENGTH-11)
    }
    END { printf "JUNIT XML SUMMARY [:%s:test]: %d suites, %d tests, %d passed, %d failed, %d skipped\n", mod, n, t, t-f-e-s, f+e, s }'
done
for m in core prov util pkix; do
  d="$m/build/test-results"
  [ -d "$d" ] || continue
  find "$d" -name 'TEST-*.xml' | xargs -r awk -v mod="$m" '
    /<testcase /{tc=$0}
    /<skipped/{c=tc; sub(/.*<testcase /,"",c); sub(/>.*$/,"",c); r=$0; sub(/^[ \t]*/,"",r); print "SKIPPED [" mod "] " c " :: " r}'
done
echo "=================== END SEAL TEST RESULTS (${leg}) ==================="
