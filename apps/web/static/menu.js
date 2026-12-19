// Closes the mobile menu after a link in it is followed, such as a section on the same page.
document.addEventListener('click', (event) => {
  if (!(event.target instanceof Element) || !event.target.closest('[data-close-menu]')) return;
  const toggle = document.getElementById('toggle-menu');
  if (toggle instanceof HTMLInputElement) toggle.checked = false;
});
