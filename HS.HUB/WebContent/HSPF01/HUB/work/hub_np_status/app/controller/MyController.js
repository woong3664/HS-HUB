/*
 * 신규 제품 제안 현황 - 화면 진입 및 목록 조회
 *   세 롤(공급사/구매팀/기술팀)이 같이 쓰는 조회 화면이라 진입 차단은 없다.
 *   롤에 따라 타이틀 문구만 바꾼다. 보이는 범위는 프로시저가 정한다.
 */
Ext.define('HUB_NP_STATUS.controller.MyController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore', 'HistStore'],

    statics: {
        loadList: function (cb) {
            var store = Ext.getStore('MyStore');

            var val = function (id) {
                var c = Ext.getCmp(id);
                return c ? c.getValue() : '';
            };

            store.load({
                params: {
                    V_TYPE: 'S_STAT',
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

                    HUB_NP_STATUS.controller.MyController.showCount(store);
                    HUB_NP_STATUS.controller.MyGridController.applyButtonState(null);

                    if (cb) { cb(); }
                }
            });
        },

        /* 건수 + 단계별 요약. 필터 변경 시에도 다시 부른다(MyGrid). */
        showCount: function (store) {
            var cnt = Ext.getCmp('gridCnt');
            if (!cnt) { return; }

            var n = function (stat) { return store.query('STAT_CD', stat).getCount(); };
            var parts = [];
            if (n('SUB')) { parts.push('접수대기 ' + n('SUB')); }
            if (n('RCV')) { parts.push('기술검토 ' + n('RCV')); }
            if (n('APR')) { parts.push('승인 ' + n('APR')); }

            cnt.setHtml(store.getCount() + ' 건' + (parts.length
                ? ' <span style="color:#1f5aa8;font-weight:700">(' + parts.join(' · ') + ')</span>'
                : ''));
        }
    },

    onLaunch: function () {
        var title = Ext.getCmp('pageTitle');
        if (title) {
            title.setHtml('신규 제품 제안 현황<span class="hub-sub">' +
                (HubUtil.isInternal()
                    ? '공급사 신규 제품 제안의 구매팀 접수 / 기술팀 승인 진행 현황'
                    : '자사 신규 제품 제안의 구매팀 접수 / 기술팀 승인 결과') +
                '</span>');
        }

        HUB_NP_STATUS.controller.MyController.loadList();
    }
});
