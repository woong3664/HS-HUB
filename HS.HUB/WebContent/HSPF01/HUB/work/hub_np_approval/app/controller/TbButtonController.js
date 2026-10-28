/*
 * 신규제품 승인 관리 - 툴바 액션
 *
 *   접수/승인 판단은 제품 설명을 읽고 하는 일이므로 상세 팝업이 정상 경로다.
 *   툴바의 판단 버튼은 상세 팝업을 여는 단축 경로로 둔다(소싱 승인 관리와 같은 이유).
 */
Ext.define('HUB_NP_APPROVAL.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#detailBtn': { click: 'onDetail' },
        '#rcvBtn':    { click: 'onDetail' },
        '#aprBtn':    { click: 'onDetail' },
        '#retBtn':    { click: 'onNeedReason' },
        '#rejBtn':    { click: 'onNeedReason' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_NP_APPROVAL.controller.MyController.loadList();
    },

    onDetail: function () {
        var rec = HUB_NP_APPROVAL.controller.MyGridController.pickOne();
        if (!rec) { return; }
        HUB_NP_APPROVAL.controller.MyGridController.openDetail(rec);
    },

    onNeedReason: function (btn) {
        var rec = HUB_NP_APPROVAL.controller.MyGridController.pickOne();
        if (!rec) { return; }

        // 미접수/미승인은 사유가 필수이고 공급사에 그대로 전달된다. 상세 팝업의 의견란으로 보낸다.
        var win = HUB_NP_APPROVAL.controller.MyGridController.openDetail(rec);
        HubUtil.toast('사유를 입력한 뒤 [' + btn.getText() + '] 를 누르세요.');
        var f = win.down('[name=V_COMMENT]');
        if (f) { f.focus(false, 300); }
    },

    onClear: function () {
        var set = function (id, v) {
            var c = Ext.getCmp(id);
            if (c) { c.setValue(v); }
        };
        set('V_DT_FR', Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
        set('V_DT_TO', new Date());
        set('V_STAT_CD', HUB_NP_APPROVAL.controller.MyController.defaultStat());
        set('V_KEYWORD', '');

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_NP_APPROVAL.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_NP_APPROVAL.controller.MyController.loadList();
        }
    }
});
