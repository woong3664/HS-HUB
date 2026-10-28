/*
 * 승인관리 - 화면 진입 및 목록 조회
 */
Ext.define('HUB_APPROVAL.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore', 'IntroStore', 'BpStore'],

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
                        var pending = store.query('STAT_CD', 'REQ').getCount();
                        cnt.setHtml(store.getCount() + ' 건' +
                            (pending > 0 ? ' <span style="color:#d33a3a;font-weight:700">(미결 ' + pending + ')</span>' : ''));
                    }

                    HUB_APPROVAL.controller.MyGridController.applyButtonState(null);

                    if (cb) { cb(); }
                }
            });
        }
    },

    onLaunch: function () {
        /*
         * 승인관리는 관리자/구매팀 전용이다.
         * 프로시저도 액션마다 ROLE_CD 를 검증하므로 여기는 안내 목적.
         */
        if (!HubUtil.isAdmin()) {
            Ext.Msg.alert('접근 권한', '승인 관리는 관리자/구매팀 전용 화면입니다.', function () {
                HubUtil.closeTab();
            });
            return;
        }

        HUB_APPROVAL.controller.MyController.loadList();
    }
});
