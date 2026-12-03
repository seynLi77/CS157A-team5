(function () {
  "use strict";

  const picker = document.getElementById("skills-picker");
  if (!picker) return;

  const search = document.getElementById("skill-search");
  const selectedSkills = document.getElementById("selected-skills");
  const noResults = document.getElementById("skills-no-results");
  const options = Array.from(picker.querySelectorAll(".skill-option"));

  function skillName(option) {
    return option.querySelector("span").textContent.trim();
  }

  function syncSelectedSkills() {
    selectedSkills.innerHTML = "";

    options.forEach(function (option) {
      const checkbox = option.querySelector("input");
      const selected = checkbox.checked;
      option.classList.toggle("is-selected", selected);

      if (!selected) return;

      const chip = document.createElement("span");
      chip.className = "selected-skill";
      chip.append(document.createTextNode(skillName(option)));

      const remove = document.createElement("button");
      remove.type = "button";
      remove.className = "selected-skill-remove";
      remove.setAttribute("aria-label", "Remove " + skillName(option));
      remove.textContent = "×";
      remove.addEventListener("click", function () {
        checkbox.checked = false;
        syncSelectedSkills();
        search.focus();
      });

      chip.append(remove);
      selectedSkills.append(chip);
    });
  }

  function filterOptions() {
    const query = search.value.trim().toLowerCase();
    let visibleCount = 0;

    options.forEach(function (option) {
      const matches = skillName(option).toLowerCase().includes(query);
      option.hidden = !matches;
      if (matches) visibleCount += 1;
    });

    noResults.hidden = visibleCount !== 0;
  }

  search.addEventListener("focus", function () {
    picker.classList.add("is-open");
    filterOptions();
  });

  search.addEventListener("input", filterOptions);

  search.addEventListener("keydown", function (event) {
    if (event.key === "Enter") {
      event.preventDefault();
      const option = options.find(function (candidate) {
        return !candidate.hidden && !candidate.querySelector("input").checked;
      });

      if (option) {
        option.querySelector("input").checked = true;
        search.value = "";
        syncSelectedSkills();
        filterOptions();
      }
    }

    if (event.key === "Backspace" && search.value === "") {
      const selected = options.filter(function (option) {
        return option.querySelector("input").checked;
      });

      if (selected.length > 0) {
        selected[selected.length - 1].querySelector("input").checked = false;
        syncSelectedSkills();
        search.focus();
      }
    }
  });

  options.forEach(function (option) {
    option
      .querySelector("input")
      .addEventListener("change", syncSelectedSkills);
  });

  document.addEventListener("click", function (event) {
    if (!picker.contains(event.target)) picker.classList.remove("is-open");
  });

  syncSelectedSkills();
})();
