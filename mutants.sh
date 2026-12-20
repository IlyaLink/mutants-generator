#!/bin/bash
# Вариант 26: «Фантастические животные»
# Генерация мутантов из animals.txt в mutants.txt по 5 правилам на основе слогов.

# ANSI-цвета для оформления вывода
NOCOLOR='\033[0m'
FG_GREEN='\033[1;32m'
FG_CYAN='\033[0;36m'
FG_YELLOW='\033[1;33m'
FG_RED='\033[1;31m'

# Вывод справки (-h / --help)
show_help() {
    echo -e "${FG_CYAN}Использование:${NOCOLOR} $0 <входной_файл> [выходной_файл]"
    echo -e "  ${FG_YELLOW}-h, --help${NOCOLOR}   показать эту справку и выйти"
    echo -e "  ${FG_YELLOW}-a, --about${NOCOLOR}  показать информацию о варианте, авторах и лицензии"
    echo ""
    echo "Если выходной файл не указан, результат сохраняется в mutants.txt."
    echo -e "Пример: $0 animals.txt mutants.txt"
}

# Вывод информации о работе (-a / --about)
show_about() {
    echo -e "${FG_GREEN}Вариант 26: «Фантастические животные»${NOCOLOR}"
    echo "Задание: скрещивание названий животных из animals.txt по набору правил"
    echo "(минимум 4 правила по количеству слогов) с сохранением в mutants.txt."
    echo "Разработчики: Илья Скрипкарев, Егор Шайхетдинов, Артем Бухмиллер (ИВТ-261)"
    echo "Лицензия: MIT"
}

# Проверка, является ли символ русской гласной
is_vowel() {
    local ch="$1"
    [[ "аеёиоуыэюяАЕЁИОУЫЭЮЯ" == *"$ch"* ]]
}

# Подсчёт количества слогов (= количеству гласных букв)
count_syllables() {
    local word="$1"
    local len=${#word}
    local count=0 i ch
    for ((i = 0; i < len; i++)); do
        ch="${word:i:1}"
        if is_vowel "$ch"; then
            ((count++))
        fi
    done
    echo "$count"
}

# Удаление последней гласной, если слово на неё оканчивается (например, лиса -> лис)
trim_last_vowel() {
    local word="$1"
    local len=${#word}
    if ((len > 0)) && is_vowel "${word:len-1:1}"; then
        echo "${word:0:len-1}"
    else
        echo "$word"
    fi
}

# Первые n слогов слова (включая согласные до следующей гласной)
prefix_n_syllables() {
    local word="$1"
    local target="$2"
    local len=${#word}
    local count=0 i ch res=""
    for ((i = 0; i < len; i++)); do
        ch="${word:i:1}"
        if is_vowel "$ch"; then
            ((count++))
            if ((count > target)); then
                break
            fi
        fi
        res+="$ch"
    done
    # Отрезаем конечную гласную перед соединительной 'о'
    trim_last_vowel "$res"
}

# Последние n слогов слова
suffix_n_syllables() {
    local word="$1"
    local target="$2"
    local total
    total=$(count_syllables "$word")
    local skip=$((total - target))
    if ((skip <= 0)); then
        echo "$word"
        return
    fi
    local len=${#word}
    local count=0 i ch start=0
    for ((i = 0; i < len; i++)); do
        ch="${word:i:1}"
        if is_vowel "$ch"; then
            ((count++))
            if ((count == skip)); then
                start=$((i + 1))
                break
            fi
        fi
    done
    echo "${word:start}"
}

# Применение 5 правил разрешённых мутаций.
# Возвращает 0 и печатает имя мутанта, если пара подходит; иначе возвращает 1.
cross_animals() {
    local a="$1"
    local b="$2"
    local sa sb prefix suffix

    sa=$(count_syllables "$a")
    sb=$(count_syllables "$b")

    # Отбрасываем слова без гласных
    if ((sa == 0 || sb == 0)); then
        return 1
    fi

    # Правило 1: 1 слог + 1 слог -> A + о + B (пример: тигр + слон -> тигрослон)
    if ((sa == 1 && sb == 1)); then
        echo "${a}о${b}"
        return 0
    fi

    # Правило 2: 2 слога + 2 слога -> основа(A) + о + B (пример: лиса + крыса -> лисокрыса)
    if ((sa == 2 && sb == 2)); then
        prefix=$(trim_last_vowel "$a")
        echo "${prefix}о${b}"
        return 0
    fi

    # Правило 3: 3+ слогов + 2+ слогов -> начало A до третьей гласной + о + часть B после предпоследней гласной
    # (пример: крокодил + собака -> крокодока)
    if ((sa >= 3 && sb >= 2)); then
        prefix=$(prefix_n_syllables "$a" 2)
        suffix=$(suffix_n_syllables "$b" 1)
        echo "${prefix}о${suffix}"
        return 0
    fi

    # Правило 4: 1 слог + 2 слога -> A + о + последний слог B
    if ((sa == 1 && sb == 2)); then
        suffix=$(suffix_n_syllables "$b" 1)
        echo "${a}о${suffix}"
        return 0
    fi

    # Правило 5: 2 слога + 1 слог -> первый слог A + о + B
    if ((sa == 2 && sb == 1)); then
        prefix=$(prefix_n_syllables "$a" 1)
        echo "${prefix}о${b}"
        return 0
    fi

    # Остальные комбинации (например, 1+3, 3+1) отбрасываются
    return 1
}

# Проверка наличия аргументов
if [[ $# -eq 0 ]]; then
    echo -e "${FG_RED}Ошибка: не указан входной файл.${NOCOLOR}" >&2
    show_help
    exit 1
fi

# Разбор флагов командной строки
case "$1" in
    -h|--help)
        show_help
        exit 0
        ;;
    -a|--about)
        show_about
        exit 0
        ;;
    -*)
        echo -e "${FG_RED}Ошибка: неизвестный параметр '$1'.${NOCOLOR}" >&2
        show_help
        exit 1
        ;;
esac

# Не принимаем больше двух аргументов (входной и выходной файлы)
if [[ $# -gt 2 ]]; then
    echo -e "${FG_RED}Ошибка: слишком много аргументов.${NOCOLOR}" >&2
    show_help
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="${2:-mutants.txt}"

# Проверка существования и прав на чтение входного файла
if [[ ! -f "$INPUT_FILE" || ! -r "$INPUT_FILE" ]]; then
    echo -e "${FG_RED}Ошибка: файл '$INPUT_FILE' не найден или недоступен для чтения.${NOCOLOR}" >&2
    exit 1
fi

# Чтение списка животных (пропуск пустых строк и символов \r)
mapfile -t animals < <(tr -d '\r' < "$INPUT_FILE" | awk 'NF {print $1}')

# Для скрещивания нужно минимум 2 записи
if [[ ${#animals[@]} -lt 2 ]]; then
    echo -e "${FG_RED}Ошибка: в файле '$INPUT_FILE' должно быть минимум 2 животных.${NOCOLOR}" >&2
    exit 1
fi

# Проверка, что выходной путь не является каталогом
if [[ -d "$OUTPUT_FILE" ]]; then
    echo -e "${FG_RED}Ошибка: '$OUTPUT_FILE' является каталогом.${NOCOLOR}" >&2
    exit 1
fi

# Защита от перезаписи входного файла (включая ./файл и симлинки)
if [[ -e "$OUTPUT_FILE" && "$INPUT_FILE" -ef "$OUTPUT_FILE" ]]; then
    echo -e "${FG_RED}Ошибка: входной и выходной файлы не могут совпадать ('$OUTPUT_FILE').${NOCOLOR}" >&2
    exit 1
fi

# Очистка выходного файла перед записью новых результатов
if ! : > "$OUTPUT_FILE" 2>/dev/null; then
    echo -e "${FG_RED}Ошибка: не удалось записать в файл '$OUTPUT_FILE'.${NOCOLOR}" >&2
    exit 1
fi

created=0
skipped=0

echo -e "${FG_CYAN}Генерация мутантов из '${INPUT_FILE}'...${NOCOLOR}"

for ((i = 0; i < ${#animals[@]}; i++)); do
    for ((j = 0; j < ${#animals[@]}; j++)); do
        # Не скрещиваем животное само с собой
        if ((i == j)); then
            continue
        fi
        a="${animals[i]}"
        b="${animals[j]}"
        if mutant=$(cross_animals "$a" "$b"); then
            if ! echo "$mutant" >> "$OUTPUT_FILE"; then
                echo -e "${FG_RED}Ошибка: не удалось записать строку в '$OUTPUT_FILE'.${NOCOLOR}" >&2
                exit 1
            fi
            echo -e "  $a ${FG_GREEN}+${NOCOLOR} $b -> ${FG_YELLOW}${mutant}${NOCOLOR}"
            ((created++))
        else
            ((skipped++))
        fi
    done
done

echo -e "\n${FG_GREEN}Готово!${NOCOLOR} Создано мутантов: ${FG_YELLOW}${created}${NOCOLOR}, отброшено пар: ${skipped}."
echo -e "Результат сохранён в: ${FG_CYAN}${OUTPUT_FILE}${NOCOLOR}"
exit 0
