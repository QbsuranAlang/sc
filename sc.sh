#!/bin/bash

function sc() {
    # 說明文件與參數檢查：如果參數少於 2 個或第一個參數是 help
    if [[ "${1}" = "help" || "$#" -lt 2 ]]; then
        echo -e "使用方法: sc \"檔名關鍵字\" \"grep 搜尋條件\""
        echo -e "範例: sc \"*.log\" \"grep -i error | grep -v debug\""
        return
    fi

    local FILE_PATTERN="${1}"
    local GREP_COMMANDS="${2}"

    # 定義一個區域變數函數，用來取代 alias 的功能，並強制加上顏色與行號
    function _color_grep() {
        \grep -n --color=always "$@"
    }

    # 將使用者輸入的 "grep" 替換成我們定義好的 "_color_grep"
    # 使用 sed 時加上 g 確保全部替換
    local READY_GREPS=$(echo "${GREP_COMMANDS}" | sed 's/\bgrep\b/_color_grep/g')

    # 用 read -r 配合 find 處理檔名，避免檔名有空白字元時炸掉
    find . -type f -name "${FILE_PATTERN}" -print0 | while IFS= read -r -d '' FILE; do

        # 建立完整的執行指令
        local CMD="cat \"${FILE}\" | ${READY_GREPS}"

        # 執行並擷取結果，這樣只需讀取檔案一次，兼顧「判斷是否有結果」與「輸出」
        local OUTPUT
        OUTPUT=$(eval "${CMD}" 2>/dev/null)

        # 如果輸出不為空，代表有搜到東西
        if [[ -n "${OUTPUT}" ]]; then
            echo -e "\e[0;106m ====== Begin of: ${FILE} ====== \e[0m"
            echo "${OUTPUT}"
            echo -e "\e[0;102m ====== End of: ${FILE} ====== \e[0m"
            echo -e "\n"
        fi
    done
}