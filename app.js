document.addEventListener('DOMContentLoaded', () => {
    // Initialize Lucide Icons
    lucide.createIcons();

    // Fetch and populate profile data dynamically from profile.json
    async function loadProfileData() {
        try {
            const response = await fetch('profile.json');
            if (!response.ok) {
                console.warn('Could not load profile.json, using static HTML defaults.');
                return;
            }
            const data = await response.json();

            // Update Name fields
            if (data.name) {
                document.title = `${data.name} | Software Engineer Portfolio`;
                const metaTitle = document.getElementById('meta-title');
                if (metaTitle) metaTitle.textContent = `${data.name} | Software Engineer Portfolio`;

                const heroName = document.getElementById('hero-name');
                if (heroName) heroName.textContent = data.name;

                const codeName = document.getElementById('code-name');
                if (codeName) codeName.textContent = `'${data.name}'`;

                const footerName = document.getElementById('footer-name');
                if (footerName) footerName.textContent = data.name;
            }

            // Update Email fields
            if (data.email) {
                const emailLinks = document.querySelectorAll('.dynamic-email-link');
                emailLinks.forEach(link => {
                    link.setAttribute('href', `mailto:${data.email}`);
                    if (link.id === 'contact-email') {
                        link.textContent = data.email;
                    }
                });
            }

            // Update Phone field
            if (data.phone) {
                const contactPhone = document.getElementById('contact-phone');
                if (contactPhone) {
                    contactPhone.setAttribute('href', `tel:${data.phone}`);
                    contactPhone.textContent = data.phone;
                }
            }

            // Update Location fields
            if (data.location) {
                const bioLocation = document.getElementById('bio-location');
                if (bioLocation) bioLocation.textContent = data.location;

                const contactLocation = document.getElementById('contact-location');
                if (contactLocation) contactLocation.textContent = data.location;
            }


        } catch (error) {
            console.error('Error loading profile data:', error);
        }
    }

    loadProfileData();

    /* ==========================================================================
       THEME MANAGEMENT (DARK / LIGHT MODE)
       ========================================================================== */
    const themeToggleBtn = document.getElementById('theme-toggle');
    const htmlElement = document.documentElement;

    // Retrieve active theme from local storage or check system preferences
    const getSavedTheme = () => {
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme) return savedTheme;
        return window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark';
    };

    // Apply designated theme
    const applyTheme = (theme) => {
        htmlElement.setAttribute('data-theme', theme);
        localStorage.setItem('theme', theme);
    };

    // Initialize Theme
    applyTheme(getSavedTheme());

    // Toggle Theme on Button Click
    themeToggleBtn.addEventListener('click', () => {
        const currentTheme = htmlElement.getAttribute('data-theme');
        const nextTheme = currentTheme === 'dark' ? 'light' : 'dark';
        applyTheme(nextTheme);
    });


    /* ==========================================================================
       MOBILE DRAWER NAVIGATION
       ========================================================================== */
    const mobileMenuToggle = document.getElementById('mobile-menu-toggle');
    const mobileMenuClose = document.getElementById('mobile-menu-close');
    const mobileDrawer = document.getElementById('mobile-drawer');
    const drawerOverlay = document.getElementById('drawer-overlay');
    const drawerLinks = document.querySelectorAll('.drawer-link');

    const openDrawer = () => {
        mobileDrawer.classList.add('open');
        drawerOverlay.classList.add('open');
        document.body.style.overflow = 'hidden'; // Disable background scroll
    };

    const closeDrawer = () => {
        mobileDrawer.classList.remove('open');
        drawerOverlay.classList.remove('open');
        document.body.style.overflow = ''; // Restore scroll
    };

    mobileMenuToggle.addEventListener('click', openDrawer);
    mobileMenuClose.addEventListener('click', closeDrawer);
    drawerOverlay.addEventListener('click', closeDrawer);

    drawerLinks.forEach(link => {
        link.addEventListener('click', closeDrawer);
    });


    /* ==========================================================================
       NAVBAR SCROLL EFFECT
       ========================================================================== */
    const navbar = document.getElementById('navbar');

    const handleNavbarScroll = () => {
        if (window.scrollY > 50) {
            navbar.classList.add('scrolled');
        } else {
            navbar.classList.remove('scrolled');
        }
    };

    window.addEventListener('scroll', handleNavbarScroll);
    handleNavbarScroll(); // Trigger initial execution


    /* ==========================================================================
       INTERSECTION OBSERVER FOR ACTIVE NAV LINKS & ANIMS
       ========================================================================== */
    const sections = document.querySelectorAll('section');
    const navLinks = document.querySelectorAll('.nav-link');

    const observerOptions = {
        root: null,
        rootMargin: '-20% 0px -60% 0px', // Trigger when section occupies mid-screen
        threshold: 0
    };

    const sectionObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                const sectionId = entry.target.getAttribute('id');

                // Update navigation links active state
                navLinks.forEach(link => {
                    if (link.getAttribute('href') === `#${sectionId}`) {
                        link.classList.add('active');
                    } else {
                        link.classList.remove('active');
                    }
                });
            }
        });
    }, observerOptions);

    sections.forEach(section => sectionObserver.observe(section));


    /* ==========================================================================
       SKILLS PROGRESS BARS ANIMATION
       ========================================================================== */
    const skillsSection = document.getElementById('skills');
    const progressFills = document.querySelectorAll('.progress-fill');

    // Reset fills to 0 initially
    progressFills.forEach(fill => {
        const targetPct = fill.style.width;
        fill.setAttribute('data-target-width', targetPct);
        fill.style.width = '0%';
    });

    const skillsObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                // Animate bars to targets
                progressFills.forEach(fill => {
                    const targetWidth = fill.getAttribute('data-target-width');
                    fill.style.width = targetWidth;
                });
                // Once animated, disconnect observer to avoid repeats
                skillsObserver.unobserve(entry.target);
            }
        });
    }, { threshold: 0.15 });

    if (skillsSection) {
        skillsObserver.observe(skillsSection);
    }


    /* ==========================================================================
       SKILLS FILTERING MATRIX
       ========================================================================== */
    const skillCategoryButtons = document.querySelectorAll('[data-skill-cat]');
    const skillCards = document.querySelectorAll('.skill-card');

    skillCategoryButtons.forEach(button => {
        button.addEventListener('click', () => {
            // Update active states
            skillCategoryButtons.forEach(btn => btn.classList.remove('active'));
            button.classList.add('active');

            const selectedCat = button.getAttribute('data-skill-cat');

            skillCards.forEach(card => {
                const cardCat = card.getAttribute('data-skill-cat');
                if (selectedCat === 'all' || cardCat === selectedCat) {
                    card.classList.remove('hidden');
                } else {
                    card.classList.add('hidden');
                }
            });
        });
    });


    /* ==========================================================================
       PROJECTS FILTERING GRID
       ========================================================================== */
    const projectFilterButtons = document.querySelectorAll('[data-filter]');
    const projectCards = document.querySelectorAll('.project-card');

    projectFilterButtons.forEach(button => {
        button.addEventListener('click', () => {
            // Update active states
            projectFilterButtons.forEach(btn => btn.classList.remove('active'));
            button.classList.add('active');

            const selectedFilter = button.getAttribute('data-filter');

            projectCards.forEach(card => {
                const cardCat = card.getAttribute('data-proj-cat');
                if (selectedFilter === 'all' || cardCat === selectedFilter) {
                    card.classList.remove('hidden');
                } else {
                    card.classList.add('hidden');
                }
            });
        });
    });



});
