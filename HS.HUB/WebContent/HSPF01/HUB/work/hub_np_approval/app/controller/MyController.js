/*
 * 신규제품 승인 관리 - 화면 진입 및 목록 조회
 */
Ext.define('HUB_NP_APPROVAL.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    statics: {
        loadList: function (cb) {
            var store = Ext.getStore('MyStore');

            var val = function (id) {
                var c = Ext.getCmp(id);
                return c ? c.getValue() : '';
            };

            store.load({
                params: {
                    V_TYPE: 'S',
                    V_DT_FR: HubUtil.ymd(val('V_DT_FR')),
                    V_DT_TO: HubUtil.ymd(val('V_DT_TO')),
                    V_STAT_CD: val('V_STAT_CD') || 'T',
                    V_KEYWORD: val('V_KEYWORD') || ''
                },
                callback: function (records, operation, success) {
                    if (!HubUtil.afterLoad(store, success, operation)) {
                        store.removeAll();
                    }

                    var cnt = Ext.getCmp('gridCnt');
                    if (cnt) {
                        // 미결 = 지금 내 판단을 기다리는 건 (구매팀 SUB / 기술팀 RCV). 서버가 MY_TURN_YN 으로 내려준다.
                        var pending = store.query('MY_TURN_YN', 'Y').getCount();
                        cnt.setHtml(store.getCount() + ' 건' +
                            (pending > 0 ? ' <span style="color:#d33a3a;font-weight:700">(미결 ' + pending + ')</span>' : ''));
                    }

                    HUB_NP_APPROVAL.controller.MyGridController.applyButtonState(null);

                    if (cb) { cb(); }
                }
            });
        },

        /* 롤별 기본 상태 필터. 화면에 들어오는 목적이 미결 처리이므로 대기 건이 먼저 보이게 한다. */
        defaultStat: function () {
            return HubUtil.isTech() ? 'RCV' : 'SUB';
        }
    },

    onLaunch: function () {
        /*
         * 구매팀/기술팀 전용이다. 공급사는 메뉴 권한에서 걸리지만 직접 URL 진입을 막는다.
         * 프로시저도 액션마다 ROLE_CD 를 검증하므로 여기는 안내 목적.
         */
        if (!HubUtil.isInternal()) {
            Ext.Msg.alert('접근 권한', '승인 관리는 구매팀/기술팀 전용 화면입니다.', function () {
                HubUtil.closeTab();
            });
            return;
        }

        var hide = function (id) {
            var b = Ext.getCmp(id);
            if (b) { b.hide(); }
        };

        if (HubUtil.isTech()) {
            /* 기술팀 : 구매팀이 접수한 건의 승인 판단 */
            hide('rcvBtn');
            hide('retBtn');
            Ext.getCmp('pageTitle').setHtml(
                '승인 관리<span class="hub-sub">구매팀이 접수한 신규 제품의 기술 승인 판단</span>');
        } else {
            /* 구매팀 : 공급사 제출 건의 접수 판단 */
            hide('aprBtn');
            hide('rejBtn');
            Ext.getCmp('pageTitle').setHtml(
                '승인 관리<span class="hub-sub">공급사 신규 제품 제안 접수 판단 후 기술팀 전달</span>');
        }

        var stat = Ext.getCmp('V_STAT_CD');
        if (stat) { stat.setValue(HUB_NP_APPROVAL.controller.MyController.defaultStat()); }

        HUB_NP_APPROVAL.controller.MyController.loadList();
    }
});
