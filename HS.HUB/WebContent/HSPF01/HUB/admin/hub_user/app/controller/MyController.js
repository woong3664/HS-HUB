/*
 * 사용자 관리 - 화면 진입 및 목록 조회
 */
Ext.define('HUB_USER.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    statics: {
        GRP_NM: { BUY: '구매', TECH: '기술', SUPP: '공급사' },
        GRP_CLS: { BUY: 'b-prior', TECH: 'b-eval', SUPP: 'b-normal' },

        grpBadge: function (grp) {
            var me = HUB_USER.controller.MyController;
            return HubUtil.badge(me.GRP_NM[grp] || '', me.GRP_CLS[grp]);
        },

        /* selectId : 조회 후 다시 선택할 아이디 (저장 직후 같은 행을 보여주기 위해) */
        loadList: function (selectId) {
            var store = Ext.getStore('MyStore');

            var val = function (id) {
                var c = Ext.getCmp(id);
                return c ? c.getValue() : '';
            };

            store.load({
                params: {
                    V_TYPE: 'S',
                    V_GRP: val('V_GRP') || 'ALL',
                    V_USE_YN: val('V_USE_YN') || 'Y',
                    V_KEYWORD: val('V_KEYWORD') || ''
                },
                callback: function (records, operation, success) {
                    if (!HubUtil.afterLoad(store, success, operation)) {
                        store.removeAll();
                    }

                    var cnt = Ext.getCmp('gridCnt');
                    if (cnt) {
                        var off = store.query('USE_YN', 'N').getCount();
                        cnt.setHtml(store.getCount() + ' 건' +
                            (off > 0 ? ' <span style="color:#74819a">(사용안함 ' + off + ')</span>' : ''));
                    }

                    HUB_USER.controller.MyGridController.applyButtonState(null);

                    if (selectId) {
                        var rec = store.getById(selectId);
                        var grid = Ext.getCmp('myGrid');
                        if (rec && grid) {
                            grid.getSelectionModel().select(rec);
                            grid.getView().focusRow(rec);
                        }
                    }
                }
            });
        },

        /* 초기 비밀번호 안내 */
        showTempPw: function (usrId, tempPw, title) {
            Ext.Msg.show({
                title: '초기 비밀번호',
                width: 380,
                buttons: Ext.Msg.OK,
                icon: Ext.Msg.INFO,
                message: Ext.String.htmlEncode(title || '') + '<br><br>' +
                    '아이디 : <b>' + Ext.String.htmlEncode(usrId) + '</b><br>' +
                    '초기 비밀번호 : <b style="font-size:16px;letter-spacing:1px">' +
                    Ext.String.htmlEncode(tempPw || '') + '</b><br><br>' +
                    '<span style="color:#74819a">사용자에게 전달하고, 로그인 후 사용자 정보에서 비밀번호를 바꾸도록 안내하세요.</span>'
            });
        }
    },

    onLaunch: function () {
        /*
         * 구매팀 전용이다. 메뉴 권한에서 걸리지만 직접 URL 진입을 막는다.
         * 서버(HUB_USER.jsp)도 요청마다 다시 확인하므로 여기는 안내 목적.
         */
        if (!HubUtil.isBuyer()) {
            Ext.Msg.alert('접근 권한', '사용자 관리는 구매팀 전용 화면입니다.', function () {
                HubUtil.closeTab();
            });
            return;
        }

        HUB_USER.controller.MyController.loadList();
    }
});
