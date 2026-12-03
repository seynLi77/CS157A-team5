(function () {
    const form = document.querySelector('form.invite');
    if (!form) return;

    const datePicker = document.getElementById('interview-date-picker');
    const dateDisplay = document.getElementById('interview-date-display');
    const dateInput = document.getElementById('interview-date');
    const timeInput = document.getElementById('interview-time');
    const whenInput = document.getElementById('when');
    const toggle = document.getElementById('interview-date-toggle');
    const calendar = document.getElementById('interview-calendar');
    const feedback = document.getElementById('interview-date-feedback');
    const today = new Date();
    const todayIso = today.getFullYear() + '-' + String(today.getMonth() + 1).padStart(2, '0') + '-' + String(today.getDate()).padStart(2, '0');
    let calendarMonth = new Date(today.getFullYear(), today.getMonth(), 1);

    function isoDate(date) {
        return date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0') + '-' + String(date.getDate()).padStart(2, '0');
    }

    function displayDate(value) {
        if (!value) return '';
        const parts = value.split('-');
        return parts[1] + ' / ' + parts[2] + ' / ' + parts[0];
    }

    function parseDate(value) {
        const match = value.trim().match(/^(\d{1,2})\s*[\/-]\s*(\d{1,2})\s*[\/-]\s*(\d{4})$/);
        if (!match) return '';
        const date = new Date(Number(match[3]), Number(match[1]) - 1, Number(match[2]));
        if (date.getFullYear() !== Number(match[3]) || date.getMonth() !== Number(match[1]) - 1 || date.getDate() !== Number(match[2])) return '';
        return isoDate(date);
    }

    function formatTyping(value) {
        const digits = value.replace(/\D/g, '').slice(0, 8);
        if (digits.length <= 2) return digits;
        if (digits.length <= 4) return digits.slice(0, 2) + ' / ' + digits.slice(2);
        return digits.slice(0, 2) + ' / ' + digits.slice(2, 4) + ' / ' + digits.slice(4);
    }

    function updateWhen() {
        whenInput.value = dateInput.value && timeInput.value ? dateInput.value + 'T' + timeInput.value : '';
    }

    function validateDate() {
        const valid = dateInput.value && dateInput.value >= todayIso;
        datePicker.classList.toggle('input-invalid', !valid);
        feedback.textContent = valid ? '' : 'Choose today or a future interview date.';
        updateWhen();
        return valid;
    }

    function renderCalendar() {
        const year = calendarMonth.getFullYear();
        const month = calendarMonth.getMonth();
        const firstDay = new Date(year, month, 1).getDay();
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        let html = '<div class="calendar-header"><button type="button" class="calendar-nav" data-calendar-action="previous" aria-label="Previous month">‹</button>'
            + '<strong>' + calendarMonth.toLocaleString('en-US', { month: 'long', year: 'numeric' }) + '</strong>'
            + '<button type="button" class="calendar-nav" data-calendar-action="next" aria-label="Next month">›</button></div>'
            + '<div class="calendar-weekdays">' + ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map(function (day) { return '<span>' + day + '</span>'; }).join('') + '</div><div class="calendar-days">';
        for (let i = 0; i < firstDay; i++) html += '<span class="calendar-empty"></span>';
        for (let day = 1; day <= daysInMonth; day++) {
            const date = new Date(year, month, day);
            const value = isoDate(date);
            const past = value < todayIso;
            const weekend = date.getDay() === 0 || date.getDay() === 6;
            const selected = value === dateInput.value;
            html += '<button type="button" class="calendar-day' + (past ? ' is-past' : '') + (weekend ? ' is-weekend' : '') + (selected ? ' is-selected' : '') + '" data-date="' + value + '"' + (past ? ' disabled' : '') + '>' + day + '</button>';
        }
        calendar.innerHTML = html + '</div>';
    }

    function openCalendar() {
        renderCalendar();
        calendar.hidden = false;
    }

    toggle.addEventListener('click', openCalendar);
    dateDisplay.addEventListener('click', openCalendar);
    calendar.addEventListener('click', function (event) {
        event.stopPropagation();
        const action = event.target.getAttribute('data-calendar-action');
        if (action) {
            calendarMonth.setMonth(calendarMonth.getMonth() + (action === 'next' ? 1 : -1));
            renderCalendar();
            return;
        }
        const selected = event.target.getAttribute('data-date');
        if (selected) {
            dateInput.value = selected;
            dateDisplay.value = displayDate(selected);
            calendar.hidden = true;
            validateDate();
        }
    });
    document.addEventListener('click', function (event) {
        if (!datePicker.contains(event.target)) calendar.hidden = true;
    });
    dateDisplay.addEventListener('input', function () {
        dateDisplay.value = formatTyping(dateDisplay.value);
        const digits = dateDisplay.value.replace(/\D/g, '');
        if (digits.length < 8) {
            dateInput.value = '';
            feedback.textContent = '';
            datePicker.classList.remove('input-invalid');
            updateWhen();
            return;
        }
        const parsed = parseDate(dateDisplay.value);
        dateInput.value = parsed;
        if (!parsed) feedback.textContent = 'Enter a valid date as MM / DD / YYYY.';
        validateDate();
    });
    timeInput.addEventListener('input', updateWhen);
    form.addEventListener('submit', function (event) {
        if (!validateDate() || !timeInput.value) {
            event.preventDefault();
            if (!timeInput.value) timeInput.classList.add('input-invalid');
        } else {
            timeInput.classList.remove('input-invalid');
        }
    });
}());
