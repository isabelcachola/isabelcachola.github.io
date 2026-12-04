// Phone navigation: toggles the main nav behind the "Menu" button below 640px.
document.querySelectorAll('.menu-button').forEach(function (button) {
  var nav = document.getElementById(button.getAttribute('aria-controls'));
  if (!nav) return;
  button.addEventListener('click', function () {
    var open = nav.classList.toggle('is-open');
    button.setAttribute('aria-expanded', open ? 'true' : 'false');
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && nav.classList.contains('is-open')) {
      nav.classList.remove('is-open');
      button.setAttribute('aria-expanded', 'false');
      button.focus();
    }
  });
});
