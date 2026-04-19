function toggleCredits() {
    const info = document.getElementById('footer-info');
    if (info) {
        if (info.style.display === 'none' || info.style.display === '') {
            info.style.display = 'block';
            window.scrollTo({ top: document.body.scrollHeight, behavior: 'smooth' });
        } else {
            info.style.display = 'none';
        }
    }
}

document.querySelectorAll('nav a').forEach(anchor => {
    anchor.addEventListener('click', function(e) {
        const targetId = this.getAttribute('href');
        if (targetId.startsWith('#')) {
            e.preventDefault();
            document.querySelector(targetId).scrollIntoView({
                behavior: 'smooth'
            });
        }
    });
});

const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.classList.add('show');
        }
    });
});

document.querySelectorAll('.info-card, section h2, .trailer-card').forEach((el) => {
    el.classList.add('hidden-off'); // Classe inicial
    observer.observe(el);
});