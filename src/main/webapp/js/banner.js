// ================================
// 배너 슬라이더 (드래그/터치 지원)
// ================================

// 더미 슬라이드 데이터(실제로는 서버에서 받아온 데이터로 대체 가능)
const banners = [
    {
        title: '라부부, NEXT?',          // 배너 제목
        desc: '우린 먼저 다음으로 간다!', // 배너 설명
        label: '',                       // 배지/라벨(없으면 빈 문자열)
        bgColor: '#f7f7f7',              // 배경색(슬라이드별 테마)
        bannerImg: '/img/크앙배너.jpg'
        ,titleColor: '#111'
        ,descColor:  '#444'
        ,labelColor: '#111'
    },
    {
        title: '지금 가입만해도</br> 풍성한 혜택',
        desc: '8월 신규회원 한정',
        label: 'WEEKLY DROP',
        bgColor: '#c6f0d6',
        bannerImg: '/img/크앙배너2.jpg'
        ,titleColor: '#0b6'
        ,descColor:  '#075e54'
        ,labelColor: '#0b6'
    },
    {
        title: 'YESEYESEE</br>FW25',
        desc: 'picnic 1차발매',
        label: 'YESEYESEE',
        bgColor: '#c6f0d6',
        bannerImg: '/img/크앙배너3.png'
        ,titleColor: 'black'
        ,descColor: 'black'
        ,labelColor: 'black'
    }
];

// 필요한 DOM 캐시
const wrapper    = document.getElementById('banner-wrapper');    // 슬라이드를 감싸는 래퍼 (수평으로 움직일 대상)
const pagination = document.getElementById('banner-pagination'); // "현재/전체" 표기 위치
const prevBtn    = document.getElementById('banner-prev');       // 이전 버튼
const nextBtn    = document.getElementById('banner-next');       // 다음 버튼
const swiper     = document.getElementById('banner-swiper');     // 전체 배너 컨테이너(필요 시 크기/overflow 제어)

// 상태값
let current   = 0;    // 현재 슬라이드 인덱스 (0-based)
let isDragging = false; // 마우스/터치 드래그 중 여부
let startX     = 0;     // 드래그 시작 X 좌표
let deltaX     = 0;     // 드래그 이동 거리(양수: 오른쪽, 음수: 왼쪽)

// ----------------------
// 1) 슬라이드 렌더링
// ----------------------
// ----------------------
// 1) 슬라이드 렌더링 (배경이미지 적용 버전)
// ----------------------
function renderSlides() {
    wrapper.innerHTML = banners.map((b) => {
        // 배경 스타일: bannerImg가 있으면 이미지, 없으면 fallback 배경색
        // 'cover'를 'contain'으로 다시 변경하여 이미지가 잘리지 않도록 함
        const bgStyle = b.bannerImg
            ? `background-image:url('${b.bannerImg}'); background-size:contain; background-position:center; background-repeat:no-repeat;`
            : `background:${b.bgColor};`;

        return `
      <div class="banner-slide" style="${bgStyle}">
        <div class="banner-content">
          <!-- 텍스트 영역 -->
          <div class="banner-text">
             <div class="banner-title" style="color:${b.titleColor || '#111'}">${b.title}</div>
            <div class="banner-desc"  style="color:${b.descColor  || '#444'}">${b.desc}</div>
          </div>


          <!-- 라벨(값이 있을 때만 렌더) -->
          ${ b.label ? `<div class="banner-label" style="color:${b.labelColor || '#111'}">${b.label}</div>` : '' }
        </div>
      </div>
    `;
    }).join('');

    updatePosition();
    updatePagination();
    adjustBannerHeight(); // 새로 추가된 함수 호출
}

// ---------------------------------
// 2) 현재 인덱스에 맞게 위치 이동
// ---------------------------------
function updatePosition(animate = true) {
    // 애니메이션 여부에 따라 transition 적용
    wrapper.style.transition = animate ? 'transform 0.6s cubic-bezier(.4,0,.2,1)' : 'none';
    // 현재 슬라이드를 화면에 보이도록 X축 이동 (슬라이드 한 장 = 100%)
    wrapper.style.transform = `translateX(${-current * 100}%)`;
}

// ---------------------------
// 3) 페이지네이션 텍스트 갱신
// ---------------------------
function updatePagination() {
    // 예: "1 / 2"
    pagination.textContent = `${current + 1} / ${banners.length}`;
}

// ----------------------
// 4) 인덱스 이동 헬퍼
// ----------------------
function goTo(idx) {
    // 경계 처리: 음수이면 마지막, 길이를 넘으면 처음으로 순환
    if (idx < 0) idx = banners.length - 1;
    if (idx >= banners.length) idx = 0;

    current = idx;       // 상태 업데이트
    updatePosition();    // 위치 이동
    updatePagination();  // 페이지 표시 업데이트
}

// 이전/다음 버튼 클릭 핸들러
prevBtn.onclick = () => goTo(current - 1);
nextBtn.onclick = () => goTo(current + 1);

// ---------------------------
// 5) 드래그(마우스) 인터랙션
// ---------------------------
wrapper.addEventListener('mousedown', (e) => {
    isDragging = true;          // 드래그 시작
    startX = e.pageX;           // 시작 X 좌표 저장
    wrapper.style.transition = 'none'; // 드래그 중에는 이동을 즉시 반영(부드럽게 끌리는 느낌)
});

wrapper.addEventListener('mousemove', (e) => {
    if (!isDragging) return;            // 드래그 중이 아니면 무시
    deltaX = e.pageX - startX;          // 현재 이동 거리 계산
    // 이동 거리의 1/10 비율로 슬라이드를 실시간 이동(너무 많은 이동을 방지)
    wrapper.style.transform = `translateX(${-current * 100 + deltaX / 10}%)`;
});

wrapper.addEventListener('mouseup', () => {
    if (!isDragging) return;
    isDragging = false;                 // 드래그 종료

    // 스와이프 판정 임계값(60px)을 넘으면 이전/다음으로 이동
    if (deltaX > 60)       goTo(current - 1); // 오른쪽으로 충분히 끌었으면 이전
    else if (deltaX < -60) goTo(current + 1); // 왼쪽으로 충분히 끌었으면 다음
    else                   updatePosition();  // 아니면 원위치로 복귀(애니메이션)

    deltaX = 0;                          // 값 초기화
});

// 드래그 중 마우스가 영역 밖으로 나가면 드래그 종료 처리
wrapper.addEventListener('mouseleave', () => {
    if (isDragging) {
        isDragging = false;
        updatePosition(); // 원위치
        deltaX = 0;
    }
});

// ---------------------------
// 6) 터치(모바일) 인터랙션
// ---------------------------
wrapper.addEventListener('touchstart', (e) => {
    isDragging = true;                    // 터치 시작
    startX = e.touches[0].pageX;          // 시작 X 좌표
    wrapper.style.transition = 'none';    // 터치 이동은 즉시 반영
});

wrapper.addEventListener('touchmove', (e) => {
    if (!isDragging) return;
    deltaX = e.touches[0].pageX - startX; // 이동 거리
    wrapper.style.transform = `translateX(${-current * 100 + deltaX / 10}%)`;
});

wrapper.addEventListener('touchend', () => {
    if (!isDragging) return;
    isDragging = false;

    // 스와이프 판정
    if (deltaX > 60)       goTo(current - 1);
    else if (deltaX < -60) goTo(current + 1);
    else                   updatePosition();

    deltaX = 0;
});

// ---------------------------
// 7) 배너 높이 동적 조절
// ---------------------------
function adjustBannerHeight() {
    const bannerImg = new Image();
    bannerImg.onload = () => {
        const aspectRatio = bannerImg.width / bannerImg.height;
        const swiperWidth = swiper.offsetWidth;
        const newHeight = swiperWidth / aspectRatio;
        swiper.style.height = `${newHeight}px`;
    };
    // 이미지가 존재할 때만 높이를 조절
    if (banners[current].bannerImg) {
        bannerImg.src = banners[current].bannerImg;
    }
}

// 창 크기가 변경될 때 높이 재조절
window.addEventListener('resize', adjustBannerHeight);

// 최초 1회 렌더링
renderSlides();
