// find_account.js (최종본)
(function () {
    // ---------- 유틸리티 함수 ----------
    const $ = (s, root = document) => root.querySelector(s);                 // 단일 요소 선택
    const $$ = (s, root = document) => Array.from(root.querySelectorAll(s)); // 여러 요소 선택
    const html = (el, s) => { if (el) el.innerHTML = s; };                   // innerHTML 설정
    const show = (el) => { if (el) el.style.display = 'block'; };            // 요소 보이기
    const hide = (el) => { if (el) el.style.display = 'none'; };             // 요소 숨기기
    const disable = (el, on) => { if (el) el.disabled = !!on; };             // 버튼/입력 비활성화

    const log = (...a) => console.log('[find-account]', ...a);               // 디버깅 로그

    // 아이디 마스킹 (앞 2글자 + 마지막 글자만 남기고 가운데는 *** 처리)
    const maskId = (id) => (!id || id.length < 3) ? '***'
        : id.substring(0, 2) + '***' + id.substring(id.length - 1);

    // ---------- 탭 전환 ----------
    (function bindTabs() {
        const tabs = $$('.tabs .tab'); // 탭 버튼 모두 선택
        if (!tabs.length) return;
        tabs.forEach(tab => {
            tab.addEventListener('click', (e) => {
                e.preventDefault(); // a태그 기본 동작 방지
                // 모든 탭 비활성화 후 클릭된 탭만 활성화
                tabs.forEach(t => t.classList.remove('active'));
                tab.classList.add('active');

                // 클릭된 탭이 "아이디" 탭인지 여부
                const isId = tab.textContent.includes('아이디');
                const idPanel = $('#panel-id');
                const pwPanel = $('#panel-pw');

                if (isId) {
                    idPanel?.classList.add('active');
                    pwPanel?.classList.remove('active');
                } else {
                    pwPanel?.classList.add('active');
                    idPanel?.classList.remove('active');
                }
            });
        });
    })();

    // ---------- 서버 통신 함수 ----------
    async function postForm(url, paramsObj) {
        const body = new URLSearchParams(paramsObj).toString(); // form-urlencoded 변환
        const res = await fetch(url, {
            method: 'POST',
            credentials: 'same-origin',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                'Accept': 'application/json',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body
        });
        if (!res.ok) {
            const txt = await res.text().catch(() => '');
            throw new Error('요청 실패 (' + res.status + '): ' + txt);
        }
        const ct = (res.headers.get('content-type') || '').toLowerCase();
        if (ct.includes('application/json')) return res.json(); // JSON 응답이면 파싱
        const txt = await res.text();
        throw new Error('서버가 JSON이 아닌 응답을 반환했습니다.\n\n' + txt);
    }

    // 컨트롤러 기본 URL 생성
    const getControllerUrl = () =>
        (document.body.getAttribute('data-context-path') || (window.CONTEXT_PATH || '')) + '/Controller';

    // HTML escape (XSS 방지)
    const escapeHtml = (s) => (s == null) ? '' :
        String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');

    // ---------- DOM 캐시 ----------
    const findIdForm = $('#findIdForm');           // 아이디 찾기 폼
    const findIdResult = $('#findIdResult');       // 아이디 결과 표시 영역
    const pwStep1Form = $('#pwStep1Form');         // 비번 찾기 step1 (이메일 입력)
    const pwCandidatesWrap = $('#pwCandidatesWrap'); // 다계정 후보 영역
    const pwStep2Form = $('#pwStep2Form');         // 비번 찾기 step2 (계정 선택)
    const candidatesBox = $('#candidates');        // 후보 라디오버튼 영역
    const pwMsg = $('#pwMsg');                     // 안내 메시지 표시 영역

    // ---------- 아이디 찾기 ----------
    if (findIdForm) {
        findIdForm.addEventListener('submit', async (e) => {
            e.preventDefault();
            const btn = $('button[type="submit"]', findIdForm);
            try {
                disable(btn, true); // 버튼 잠금
                const mb_name = $('input[name="mb_name"]', findIdForm)?.value?.trim() || '';
                const mb_email = $('input[name="mb_email"]', findIdForm)?.value?.trim() || '';
                log('findId submit', {mb_name, mb_email});

                // 서버 요청
                const data = await postForm(getControllerUrl(), {
                    type: 'findAccountApi', op: 'findId', mb_name, mb_email
                });

                if (!data.success) {
                    alert(data.message || '아이디 조회에 실패했습니다.');
                    return;
                }

                // 결과 리스트 렌더링
                html(findIdResult, '');
                const ids = Array.isArray(data.ids) ? data.ids : [];
                if (ids.length === 0) {
                    const li = document.createElement('li');
                    li.textContent = '일치하는 계정을 찾지 못했습니다.';
                    findIdResult.appendChild(li);
                } else {
                    ids.forEach(id => {
                        const li = document.createElement('li');
                        li.textContent = maskId(id); // 마스킹된 아이디 표시
                        findIdResult.appendChild(li);
                    });
                }
            } catch (err) {
                console.error(err);
                alert(err.message || '네트워크 오류');
            } finally {
                disable(btn, false); // 버튼 해제
            }
        });
    }

    // ---------- 비밀번호 재설정 1단계 ----------
    if (pwStep1Form) {
        pwStep1Form.addEventListener('submit', async (e) => {
            e.preventDefault();
            if (pwMsg) pwMsg.textContent = '';
            hide(pwCandidatesWrap);
            html(candidatesBox, '');

            const btn = $('button[type="submit"]', pwStep1Form);
            try {
                disable(btn, true);
                const mb_name = $('input[name="mb_name"]', pwStep1Form)?.value?.trim() || '';
                const mb_email = $('input[name="mb_email"]', pwStep1Form)?.value?.trim() || '';
                log('pw step1 submit', {mb_name, mb_email});

                // 서버에 비번 재설정 요청
                const data = await postForm(getControllerUrl(), {
                    type: 'findAccountApi', op: 'requestPwReset', mb_name, mb_email
                });

                if (!data.success) {
                    pwMsg.textContent = data.message || '요청 처리 중 오류가 발생했습니다.';
                    return;
                }

                if (data.sent) { // 단일 계정인 경우
                    pwMsg.textContent = '재설정 링크를 이메일로 보냈습니다.';
                    return;
                }

                // 다계정인 경우 → 후보 선택 화면 표시
                if (pwStep2Form) {
                    const hiddenEmail = $('input[name="mb_email"]', pwStep2Form);
                    if (hiddenEmail) hiddenEmail.value = mb_email; // step2 폼에 이메일 전달
                }
                const cands = Array.isArray(data.candidates) ? data.candidates : [];
                if (cands.length === 0) {
                    pwMsg.textContent = '후보 계정을 가져오지 못했습니다.';
                    return;
                }

                // 후보 계정 라디오 버튼 목록 렌더링
                html(candidatesBox, cands.map(c => {
                    const mbIdx = escapeHtml(c.mb_idx);
                    const mbId = escapeHtml(c.mb_id);
                    const name = escapeHtml(c.mb_name);
                    return `
                        <label class="radio-item">
                          <input type="radio" name="mb_idx" value="${mbIdx}" required>
                          <span>${maskId(mbId)}</span> <span style="color:#666;">(${name})</span>
                        </label>`;
                }).join(''));
                show(pwCandidatesWrap); // 후보 영역 보이기

            } catch (err) {
                console.error(err);
                alert(err.message || '네트워크 오류');
            } finally {
                disable(btn, false);
            }
        });
    }

    // ---------- 비밀번호 재설정 2단계 ----------
    if (pwStep2Form) {
        pwStep2Form.addEventListener('submit', async (e) => {
            e.preventDefault();
            if (pwMsg) pwMsg.textContent = '';

            const btn = $('button[type="submit"]', pwStep2Form);
            try {
                disable(btn, true);
                const mb_email = $('input[name="mb_email"]', pwStep2Form)?.value || '';
                const checked = $('input[name="mb_idx"]:checked', pwStep2Form);
                const mb_idx = checked ? checked.value : '';
                log('pw step2 submit', {mb_email, mb_idx});

                // 서버에 최종 비번 재설정 요청
                const data = await postForm(getControllerUrl(), {
                    type: 'findAccountApi', op: 'requestPwResetConfirm', mb_email, mb_idx
                });

                if (!data.success) {
                    pwMsg.textContent = data.message || '요청 처리 중 오류가 발생했습니다.';
                    return;
                }

                if (data.sent) {
                    pwMsg.textContent = '재설정 링크를 이메일로 보냈습니다.';
                    hide(pwCandidatesWrap); // 후보 영역 닫기
                    html(candidatesBox, '');
                    pwStep2Form.reset();    // 2단계 폼은 초기화
                } else {
                    pwMsg.textContent = '메일 발송 여부를 확인할 수 없습니다.';
                }
            } catch (err) {
                console.error(err);
                alert(err.message || '네트워크 오류');
            } finally {
                disable(btn, false);
            }
        });
    }
})();