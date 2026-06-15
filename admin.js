document.addEventListener('DOMContentLoaded', () => {
    // Initialize Lucide Icons
    lucide.createIcons();

    const profileEditorForm = document.getElementById('profile-editor-form');
    const profileAlert = document.getElementById('profile-alert');
    const submitBtn = profileEditorForm ? profileEditorForm.querySelector('.btn-submit') : null;
    const submitBtnText = submitBtn ? submitBtn.querySelector('span') : null;

    // Fetch and populate profile data dynamically from profile.json
    async function loadProfileData() {
        try {
            const response = await fetch('profile.json');
            if (!response.ok) {
                console.warn('Could not load profile.json.');
                return;
            }
            const data = await response.json();
            
            // Populate form values for editing
            const editName = document.getElementById('edit-name');
            if (editName && data.name) editName.value = data.name;
            
            const editEmail = document.getElementById('edit-email');
            if (editEmail && data.email) editEmail.value = data.email;
            
            const editPhone = document.getElementById('edit-phone');
            if (editPhone && data.phone) editPhone.value = data.phone;
            
            const editLocation = document.getElementById('edit-location');
            if (editLocation && data.location) editLocation.value = data.location;
        } catch (error) {
            console.error('Error loading profile data:', error);
        }
    }
    
    // Initial load of profile data
    loadProfileData();

    if (profileEditorForm) {
        profileEditorForm.addEventListener('submit', async (e) => {
            e.preventDefault();

            // Retrieve field values
            const nameVal = document.getElementById('edit-name').value.trim();
            const emailVal = document.getElementById('edit-email').value.trim();
            const phoneVal = document.getElementById('edit-phone').value.trim();
            const locationVal = document.getElementById('edit-location').value.trim();

            if (!nameVal || !emailVal || !phoneVal || !locationVal) {
                showProfileAlert('Please fill out all fields.', 'error');
                return;
            }

            // Show loading state
            submitBtn.disabled = true;
            const originalText = submitBtnText.textContent;
            submitBtnText.textContent = 'Saving Profile...';

            try {
                const updatedProfile = {
                    name: nameVal,
                    email: emailVal,
                    phone: phoneVal,
                    location: locationVal
                };

                const response = await fetch('/api/profile', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(updatedProfile)
                });

                if (!response.ok) {
                    throw new Error('Server responded with an error when saving.');
                }

                const result = await response.json();
                
                // Immediately refresh form input data dynamically
                await loadProfileData();
                
                showProfileAlert('Success! Profile updated and saved to profile.json.', 'success');
            } catch (error) {
                console.error('Error saving profile:', error);
                showProfileAlert('Error saving profile. Make sure the server is running.', 'error');
            } finally {
                if (submitBtn && submitBtnText) {
                    submitBtn.disabled = false;
                    submitBtnText.textContent = originalText;
                }
            }
        });
    }

    const showProfileAlert = (message, type) => {
        if (!profileAlert) return;
        profileAlert.className = `form-alert ${type}`;
        profileAlert.innerHTML = `
            <i data-lucide="${type === 'success' ? 'check-circle' : 'alert-circle'}"></i>
            <span>${message}</span>
        `;
        // Re-run Lucide on the newly injected element
        lucide.createIcons();

        // Clear after a delay
        setTimeout(() => {
            profileAlert.className = 'form-alert hidden';
        }, 5000);
    };
});
