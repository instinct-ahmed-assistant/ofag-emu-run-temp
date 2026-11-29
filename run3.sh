#!/bin/bash
P=com.oneforallgood.monitor
mkdir -p out
adb install emu.apk | tee out/install.txt
adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 6
adb shell am force-stop $P
adb shell run-as $P mkdir -p files
adb shell "run-as $P sh -c 'cat > files/fixture.json'" < fixture.json
adb shell "run-as $P sh -c 'cat > files/stock.json'" < stock.json
start(){ adb shell am force-stop $P; sleep 1; adb shell am start -n $P/.OrdersActivity --es fixture 1 --es now 2026-11-28T10:00:00Z --es theme light "$@" > /dev/null; sleep 9; }
snap(){ adb exec-out screencap -p > out/$1.png; }
dumpime(){ adb shell dumpsys input_method | grep -E "mInputShown|mIsInputViewShown|isInputViewShown" | head -3 > out/$1.ime.txt; adb shell dumpsys window | grep -E "mCurrentFocus|InputMethod" | head -4 >> out/$1.ime.txt; }
# A) stock answer WITH data via the assistant chip
start
python3 tap.py content-desc "المزيد" | tee -a out/steps.txt; sleep 2
python3 tap.py text "اسأل المساعد" | tee -a out/steps.txt; sleep 3; snap s1-sheet-before
python3 tap.py text "المخزون والنواقص" | tee -a out/steps.txt; sleep 3; snap s2-stock-answer
adb shell input swipe 270 800 270 250 400; sleep 1; snap s3-stock-answer-scrolled
adb shell input swipe 270 800 270 250 400; sleep 1; snap s3b-stock-answer-scrolled2
# B) keyboard over the sheet
python3 tap.py class "android.widget.EditText" | tee -a out/steps.txt; sleep 2; snap k1-keyboard-up; dumpime k1
adb shell input text "stock"; sleep 1; snap k2-typed; dumpime k2
adb shell input keyevent 66; sleep 3; snap k3-after-enter
adb shell input keyevent 4; sleep 1; snap k4-after-back; dumpime k4
# C) stock tools sheet opened directly (menu is disabled by design when the server call errors)
start --es emuopen stock; sleep 2; snap t1-stock-tools
adb shell input swipe 270 800 270 250 400; sleep 1; snap t2-stock-tools-scrolled
python3 tap.py class "android.widget.EditText" | tee -a out/steps.txt; sleep 2; snap t3-stock-tools-keyboard; dumpime t3
adb shell input text "para"; sleep 1; snap t4-search-typed; dumpime t4
adb logcat -d | grep -i "FATAL EXCEPTION\|ANR in" | head -5 > out/fatal.txt; echo "fatal lines: $(wc -l < out/fatal.txt)"
