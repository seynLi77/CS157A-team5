document.addEventListener('DOMContentLoaded', function () {
    document.querySelectorAll('[data-message-target]').forEach(function (trigger) {
        const dialog = document.getElementById(trigger.getAttribute('data-message-target'));
        if (!dialog) return;
        trigger.addEventListener('click', function () { dialog.showModal(); });
        dialog.querySelector('[data-close-message]').addEventListener('click', function () { dialog.close(); });
        dialog.addEventListener('click', function (event) {
            if (event.target === dialog) dialog.close();
        });
    });
});
