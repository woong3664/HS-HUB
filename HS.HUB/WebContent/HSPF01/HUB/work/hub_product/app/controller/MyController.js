/*
 * 제품소개 및 제안 - 화면 진입 및 목록 조회
 *
 *   한 화면을 공급사와 사내가 함께 쓴다.
 *   진입 시 롤에 따라 툴바 구성과 타이틀 문구를 바꾼다.
 *   실제 권한 판정은 프로시저가 하고, 여기는 불필요한 버튼을 감추는 역할이다.
 */
Ext.define('HUB_PRODUCT.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore', 'SrcStore', 'FileStore'],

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
                    V_SRC_NO: val('V_SRC_NO') || '',
                    V_KEYWORD: val('V_KEYWORD') || ''
                },
                callback: function (records, operation, success) {
                    if (!HubUtil.afterLoad(store, success, operation)) {
                        store.removeAll();
                    }

                    var cnt = Ext.getCmp('gridCnt');
                    if (cnt) {
                        var pending = store.query('STAT_CD', 'SUB').getCount();
                        cnt.setHtml(store.getCount() + ' 건' +
                            (pending > 0 && HubUtil.isInternal()
                                ? ' <span style="color:#1f5aa8;font-weight:700">(검토대기 ' + pending + ')</span>'
                                : ''));
                    }

                    HUB_PRODUCT.controller.MyGridController.applyButtonState(null);

                    if (cb) { cb(); }
                }
            });
        }
    },

    onLaunch: function () {
        var internal = HubUtil.isInternal();

        var hide = function (id) {
            var b = Ext.getCmp(id);
            if (b) { b.hide(); }
        };

        if (internal) {
            /* 사내 : 제안을 등록하지 않는다. 평가만 한다. */
            hide('newBtn');
            hide('delBtn');
            hide('submitBtn');
            Ext.getCmp('pageTitle').setHtml(
                '소싱 현황<span class="hub-sub">공급사 제안 검토 및 채택</span>');
        } else {
            /* 공급사 : 자사 제안만 등록/수정/제출한다. 평가 버튼은 없다. */
            hide('evalBtn');
            hide('adoptBtn');
            hide('rejBtn');
            Ext.getCmp('pageTitle').setHtml(
                '소싱 현황<span class="hub-sub">소개요청 받은 소싱건에 제품 제안 등록</span>');
        }

        HUB_PRODUCT.controller.MyController.loadList();
    }
});
