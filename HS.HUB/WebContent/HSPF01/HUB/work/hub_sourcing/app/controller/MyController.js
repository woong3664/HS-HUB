/*
 * 소싱센터 - 화면 진입 및 목록 조회
 *
 *   목록 재조회는 여러 곳(툴바 조회, 저장 후, 상태전이 후)에서 필요하다.
 *   statics.loadList 한 곳에만 두고 모두 이걸 부르게 해서
 *   검색조건 수집 로직이 갈라지지 않게 한다.
 */
Ext.define('HUB_SOURCING.controller.MyController', {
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
                    var ctl = HUB_SOURCING.controller.MyGridController;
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
         * 소싱센터는 기술팀/관리자 화면이다.
         * 메뉴 권한(Z_HUB_MENU_AUTH_HSPF)에서 이미 걸리지만,
         * 직접 URL 로 들어오는 경우를 대비해 화면에서도 한 번 막는다.
         * 서버 프로시저도 소유자/롤을 검증하므로 이건 안내 목적이다.
         */
        if (!HubUtil.isInternal()) {
            Ext.Msg.alert('접근 권한', '소싱 요청은 기술팀/구매팀 전용 화면입니다.', function () {
                HubUtil.closeTab();
            });
            return;
        }

        HUB_SOURCING.controller.MyController.loadList();
    }
});
