document.addEventListener('DOMContentLoaded', function() {
    const styleGridContainer = document.getElementById('styleGridContainer');
    const modal = document.getElementById('styleModal');
    const closeButton = document.querySelector('.close-button');
    const modalUsername = document.getElementById('modalUsername');
    const modalFullContent = document.getElementById('modalFullContent');

    function parseImagePaths(jsonString) {
        let paths = [];
        if (jsonString) {
            try {
                if (jsonString.startsWith('[') && jsonString.endsWith(']')) {
                    paths = JSON.parse(jsonString);
                } else {
                    paths = [jsonString];
                }
            } catch (e) {
                console.error('Error parsing image JSON, attempting fallback:', e, jsonString);
                if (jsonString.includes(',')) {
                    let cleanedString = jsonString.replace(/^[[\\]\\s]+|[[\]\\s]+$/g, '');
                    paths = cleanedString.split(',').map(path => path.trim());
                } else {
                    paths = [jsonString];
                }
            }
        }
        return paths.filter(path => path);
    }

    if (styleGridContainer) {
        styleGridContainer.addEventListener('click', function(event) {
            const item = event.target.closest('.style-item');
            if (!item) return;

            const username = item.dataset.username;
            const imageUrl = item.dataset.image;
            const fullContent = item.dataset.fullContent;

            modalUsername.textContent = username;
            modalFullContent.textContent = fullContent;

            const imageContainer = document.getElementById('modalImageContainer');
            imageContainer.innerHTML = '';

            const imagePaths = parseImagePaths(imageUrl);
            let currentImageIndex = 0;

            if (imagePaths.length > 0 && imagePaths[0]) {
                const carouselWrapper = document.createElement('div');
                carouselWrapper.className = 'carousel-wrapper';

                const carouselInner = document.createElement('div');
                carouselInner.className = 'carousel-inner';

                imagePaths.forEach((path, index) => {
                    if (path) {
                        const img = document.createElement('img');
                        img.src = path;
                        img.alt = `스타일 이미지 ${index + 1}`;
                        img.className = 'carousel-image';
                        carouselInner.appendChild(img);
                    }
                });

                carouselWrapper.appendChild(carouselInner);
                imageContainer.appendChild(carouselWrapper);

                const modalBody = document.querySelector('.modal-body');

                const existingPrevButton = modalBody.querySelector('.carousel-button.prev');
                const existingNextButton = modalBody.querySelector('.carousel-button.next');
                if (existingPrevButton) {
                    modalBody.removeChild(existingPrevButton);
                }
                if (existingNextButton) {
                    modalBody.removeChild(existingNextButton);
                }

                if (imagePaths.length > 1) {
                    const prevButton = document.createElement('button');
                    prevButton.className = 'carousel-button prev';
                    prevButton.innerHTML = '&#10094;';

                    const nextButton = document.createElement('button');
                    nextButton.className = 'carousel-button next';
                    nextButton.innerHTML = '&#10095;';

                    modalBody.appendChild(prevButton);
                    modalBody.appendChild(nextButton);

                    const showImage = (index) => {
                        const images = carouselInner.querySelectorAll('.carousel-image');
                        images.forEach((img, i) => {
                            img.style.display = (i === index) ? 'block' : 'none';
                        });
                        prevButton.style.display = (index === 0) ? 'none' : 'block';
                        nextButton.style.display = (index === images.length - 1) ? 'none' : 'block';
                    };

                    prevButton.addEventListener('click', () => {
                        currentImageIndex = (currentImageIndex > 0) ? currentImageIndex - 1 : 0;
                        showImage(currentImageIndex);
                    });

                    nextButton.addEventListener('click', () => {
                        currentImageIndex = (currentImageIndex < imagePaths.length - 1) ? currentImageIndex + 1 : imagePaths.length - 1;
                        showImage(currentImageIndex);
                    });

                    showImage(currentImageIndex);
                } else {
                    const images = carouselInner.querySelectorAll('.carousel-image');
                    images.forEach((img, i) => {
                        img.style.display = (i === 0) ? 'block' : 'none';
                    });
                }
            } else {
                console.log('No valid image paths found for modal.');
            }

            const cmOiIdx = item.dataset.cmOiIdx;
            const modalProductInfo = document.getElementById('modalProductInfo');
            modalProductInfo.innerHTML = '';

            if (cmOiIdx) {
                fetch(`/Controller?type=getProductDetails&cm_oi_idx=${cmOiIdx}`)
                    .then(response => response.json())
                    .then(data => {
                        if (data && data.pd_name && data.pd_img_url && data.pd_idx) {
                            const productLink = document.createElement('a');
                            productLink.href = `/Controller?type=productDetail&pd_idx=${data.pd_idx}`;
                            productLink.style.display = 'block';
                            productLink.style.marginTop = '15px';

                            const productImage = document.createElement('img');
                            productImage.src = '/product_img/' + data.pd_img_url;
                            productImage.alt = data.pd_name;
                            productImage.style.width = '100px';
                            productImage.style.height = 'auto';
                            productImage.style.marginRight = '10px';
                            productImage.style.verticalAlign = 'middle';

                            const productName = document.createElement('span');
                            productName.textContent = data.pd_name;
                            productName.style.fontWeight = 'bold';
                            productName.style.verticalAlign = 'middle';

                            productLink.appendChild(productImage);
                            productLink.appendChild(document.createElement('br'));
                            productLink.appendChild(productName);
                            modalProductInfo.appendChild(productLink);
                        } else {
                            modalProductInfo.textContent = '상품 정보를 찾을 수 없습니다.';
                        }
                    })
                    .catch(error => {
                        console.error('Error fetching product details:', error);
                        modalProductInfo.textContent = '상품 정보를 불러오는 중 오류가 발생했습니다.';
                    });
            }

            modal.style.display = 'block';
            document.body.classList.add('modal-open');
        });
    }

    if(closeButton) {
        closeButton.addEventListener('click', function() {
            modal.style.display = 'none';
            document.body.classList.remove('modal-open');
        });
    }

    window.addEventListener('click', function(event) {
        if (event.target == modal) {
            modal.style.display = 'none';
            document.body.classList.remove('modal-open');
        }
    });
});