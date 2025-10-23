function attachFaqItemListeners() {
    const faqItems = document.querySelectorAll('.faq-item');

    faqItems.forEach(item => {
        const question = item.querySelector('.question');
        // Remove existing listeners to prevent duplicates if called multiple times
        const oldQuestion = question.cloneNode(true);
        question.parentNode.replaceChild(oldQuestion, question);

        oldQuestion.addEventListener('click', () => {
            // 현재 클릭된 FAQ 항목에만 'active' 클래스를 토글 (추가/제거)
            oldQuestion.parentNode.classList.toggle('active');
        });
    });
}

document.addEventListener('DOMContentLoaded', function() {
    attachFaqItemListeners(); // Call on initial load
});