/*
 * 화승HUB 공용 유틸  (클래스명 Hub.Util / 별칭 HubUtil)
 *
 *   각 화면 app.js 에서 아래처럼 경로를 잡아 쓴다.
 *     Ext.Loader.setConfig({ paths: { 'Hub': '/HSPF01/HUB/common/js' } });
 *
 *   세 화면(소싱센터 / 승인관리 / 제품소개및제안)이 같은 서버 응답 규약과
 *   같은 배지 표기를 쓰기 때문에, 화면마다 복붙하지 않고 여기에 모았다.
 *
 *   서버 응답 규약
 *     조회 : { success:true,  resultList:[...] }
 *     액션 : { success:true,  message:'...', outNo:'...' }
 *     실패 : { success:false, code:'...', message:'사용자에게 보여줄 문구' }
 */
Ext.define('Hub.Util', {
    singleton: true,
    alternateClassName: 'HubUtil',

    /* ------------------------------------------------------------------
       로그인 컨텍스트
         프레임(MainView)의 히든필드에서 읽는다. 화면 표시/분기 용도로만 쓴다.
         서버는 이 값을 신뢰하지 않고 세션에서 다시 확정한다(HubContext.jsp).
       ------------------------------------------------------------------ */
    ctx: function () {
        var get = function (id) {
            try {
                var c = parent.Ext.getCmp(id);
                return c ? (c.getValue() || '') : '';
            } catch (e) {
                return '';
            }
        };
        return {
            compId: get('GCOMP_ID'),
            usrId: get('GUSER_ID'),
            usrNm: get('GUSER_NM'),
            roleCd: get('GROLE_CD'),
            bpCd: get('GBP_CD'),
            deptCd: get('GDEPT_CD')
        };
    },

    /* 사내 사용자(관리자/구매팀/기술팀) 여부. 그 외는 공급사로 본다. */
    isInternal: function () {
        var r = this.ctx().roleCd;
        return r === 'AD' || r === 'HUB_TECH';
    },

    isAdmin: function () {
        return this.ctx().roleCd === 'AD';
    },

    /*
     * 구매팀 = AD 또는 네트웍스(00000) 7101 부서. 사용자 관리 화면 진입 판정에 쓴다.
     * 서버(HubMenuList.jsp / HUB_USER.jsp)도 같은 조건으로 다시 판정한다.
     */
    isBuyer: function () {
        var c = this.ctx();
        return c.roleCd === 'AD' || (c.bpCd === '00000' && c.deptCd === '7101');
    },

    /* 기술팀. 신규제품 승인 관리에서 구매팀(접수)과 기술팀(승인)의 버튼을 가른다. */
    isTech: function () {
        return this.ctx().roleCd === 'HUB_TECH';
    },

    /* ------------------------------------------------------------------
       렌더러
       ------------------------------------------------------------------ */

    /* 상태 배지. cls 는 HUB_CODE_HSPF.ATTR1 (b-wait, b-done ...) */
    badge: function (text, cls) {
        if (!text) { return ''; }
        return '<span class="hub-badge ' + (cls || 'b-normal') + '">' +
            Ext.String.htmlEncode(text) + '</span>';
    },

    /* 첨부 보유 표시. R3 의 ☑ MSDS / ☐ TDS 표기 */
    docChip: function (label, has) {
        var on = (has === 'Y' || has === true);
        return '<span class="hub-doc ' + (on ? 'on' : 'off') + '">' +
            (on ? '☑ ' : '☐ ') + Ext.String.htmlEncode(label) + '</span>';
    },

    /* 승인 대기 경과일. 3일 이상이면 빨갛게 */
    waitDays: function (days) {
        if (days === null || days === undefined || days === '') { return ''; }
        var n = Number(days);
        if (isNaN(n)) { return ''; }
        return n >= 3
            ? '<span class="hub-wait-late">' + n + '일</span>'
            : n + '일';
    },

    /* 수량/금액 */
    num: function (v) {
        if (v === null || v === undefined || v === '') { return ''; }
        return Ext.util.Format.number(v, '0,000.####');
    },

    /* ------------------------------------------------------------------
       코드 스토어
         화면마다 인라인 스토어를 만들지 않도록 팩토리로 제공한다.
       ------------------------------------------------------------------ */
    codeStore: function (mastCd, allYn) {
        return Ext.create('Ext.data.Store', {
            fields: ['DTL_CD', 'DTL_NM', 'ATTR1'],
            autoLoad: true,
            proxy: {
                type: 'ajax',
                url: '/HSPF01/HUB/common/sql/HUB_CODE.jsp',
                extraParams: {
                    V_MAST_CD: mastCd,
                    V_ALL_YN: allYn ? 'Y' : 'N'
                },
                reader: { type: 'json', rootProperty: 'resultList' }
            }
        });
    },

    /* ------------------------------------------------------------------
       액션 호출
         조회가 아닌 모든 쓰기 동작(등록/수정/삭제/승인/반려/소개요청/제출)에 쓴다.
         성공/실패 판정과 사용자 안내를 한 곳에서 처리해
         화면별로 다르게 처리되는 일을 막는다.

         cfg = { url, params, confirm, mask, successMsg, success(fn), failure(fn) }
       ------------------------------------------------------------------ */
    action: function (cfg) {
        var me = this;

        var run = function () {
            var mask = null;
            if (cfg.mask) {
                mask = new Ext.LoadMask({ target: cfg.mask, msg: '처리 중...' });
                mask.show();
            }

            Ext.Ajax.request({
                url: cfg.url,
                method: 'POST',
                params: cfg.params || {},
                timeout: 120000,
                callback: function (opts, ok, response) {
                    if (mask) { mask.destroy(); }

                    if (!ok) {
                        Ext.Msg.alert('오류', '서버와 통신할 수 없습니다. 잠시 후 다시 시도하세요.');
                        if (cfg.failure) { cfg.failure(null); }
                        return;
                    }

                    var res;
                    try {
                        res = Ext.JSON.decode(response.responseText);
                    } catch (e) {
                        // 서버가 JSON 이 아닌 것을 내려준 경우(컨테이너 에러 페이지 등)
                        Ext.Msg.alert('오류', '서버 응답을 해석할 수 없습니다. 관리자에게 문의하세요.');
                        if (cfg.failure) { cfg.failure(null); }
                        return;
                    }

                    if (res.success === false) {
                        if (res.code === 'NO_SESSION') {
                            Ext.Msg.alert('세션 만료', res.message || '다시 로그인해 주세요.', function () {
                                parent.window.location = '/index.jsp';
                            });
                        } else {
                            Ext.Msg.alert('확인', res.message || '처리에 실패했습니다.');
                        }
                        if (cfg.failure) { cfg.failure(res); }
                        return;
                    }

                    if (cfg.successMsg !== false) {
                        me.toast(cfg.successMsg || res.message || '처리되었습니다.');
                    }
                    if (cfg.success) { cfg.success(res); }
                }
            });
        };

        if (cfg.confirm) {
            Ext.Msg.confirm('확인', cfg.confirm, function (btn) {
                if (btn === 'yes') { run(); }
            });
        } else {
            run();
        }
    },

    /* 조회 스토어 load 의 공통 실패 처리. store.load({callback}) 안에서 호출한다. */
    afterLoad: function (store, success, operation) {
        if (success) { return true; }

        var msg = '조회 중 오류가 발생했습니다.';
        try {
            var res = Ext.JSON.decode(operation.getResponse().responseText);
            if (res && res.message) { msg = res.message; }
            if (res && res.code === 'NO_SESSION') {
                Ext.Msg.alert('세션 만료', msg, function () {
                    parent.window.location = '/index.jsp';
                });
                return false;
            }
        } catch (e) { /* 응답이 JSON 이 아니면 기본 문구를 쓴다 */ }

        Ext.Msg.alert('오류', msg);
        return false;
    },

    toast: function (msg) {
        Ext.toast({
            title: ' ',
            timeout: 1600,
            html: Ext.String.htmlEncode(msg),
            style: 'text-align: center',
            align: 't',
            width: 260
        });
    },

    /* 현재 탭 닫기. 프레임의 myTab 을 기준으로 한다. */
    closeTab: function () {
        try {
            var tab = parent.Ext.getCmp('myTab');
            var active = tab.getActiveTab();
            tab.remove(tab.items.indexOf(active), true);
        } catch (e) {
            Ext.Msg.alert('확인', '탭을 닫을 수 없습니다.');
        }
    },

    /* YYYY-MM-DD 문자열. 서버 파라미터로 넘길 때 사용 */
    ymd: function (v) {
        if (!v) { return ''; }
        return Ext.isDate(v) ? Ext.Date.format(v, 'Y-m-d') : String(v);
    }
});
