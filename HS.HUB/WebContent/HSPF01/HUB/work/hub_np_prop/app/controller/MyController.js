/*
 * 신규 제품 제안 - 화면 진입 및 목록 조회
 *   목록 재조회는 statics.loadList 한 곳에만 둔다(소싱 요청과 같은 이유).
 */
Ext.define('HUB_NP_PROP.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    statics: {
        /* 검색폼 값을 읽어 목록을 다시 읽는다. cb 는 완료 콜백(선택). */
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
                    V_CAT_CD: val('V_CAT_CD') || 'T',
                    V_KEYWORD: val('V_KEYWORD') || ''
                },
                callback: function (records, operation, success) {
                    if (!HubUtil.afterLoad(store, success, operation)) {
                        store.removeAll();
                    }

                    var cnt = Ext.getCmp('gridCnt');
                    if (cnt) {
                        cnt.setHtml(store.getCount() + ' 건');
                    }

                    // 목록이 갱신되면 이전 선택은 무효다. 버튼을 잠근다.
                    var ctl = HUB_NP_PROP.controller.MyGridController;
                    if (ctl && ctl.applyButtonState) {
                        ctl.applyButtonState(null);
                    }

                    if (cb) { cb(); }
                }
            });
        }
    },

    onLaunch: function () {
        /*
         * 신규 제품 제안은 공급사 화면이다.
         * 메뉴 권한(Z_HUB_MENU_AUTH_HSPF)에서 이미 걸리지만,
         * 직접 URL 로 들어오는 경우를 대비해 화면에서도 한 번 막는다.
         * 서버 프로시저도 롤/공급사코드를 검증하므로 이건 안내 목적이다.
         */
        if (HubUtil.isInternal()) {
            Ext.Msg.alert('접근 권한', '신규 제품 제안은 공급사 전용 화면입니다.<br>' +
                '진행 상황은 [신규 제품 제안 현황], 판단은 [승인 관리] 에서 하세요.', function () {
                HubUtil.closeTab();
            });
            return;
        }

        HUB_NP_PROP.controller.MyController.loadList();
    }
});
