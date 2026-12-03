document.addEventListener("DOMContentLoaded", () => {
  const search = document.querySelector("[data-table-search]");
  if (search) search.addEventListener("input", () => {
    const term = search.value.toLowerCase();
    document.querySelectorAll("tbody tr").forEach(row => {
      row.hidden = !row.innerText.toLowerCase().includes(term);
    });
  });
});
