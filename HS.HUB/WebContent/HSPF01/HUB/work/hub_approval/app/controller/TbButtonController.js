/*
 * 승인관리 - 툴바 액션
 *
 *   승인/반려는 요구사양을 읽고 판단하는 일이므로 상세 팝업이 정상 경로다.
 *   툴바의 승인/반려는 상세 팝업을 열어 해당 처리로 유도한다.
 *   (툴바에서 곧바로 승인하면 내용을 안 보고 승인하는 흐름이 되기 쉽다)
 */
Ext.define('HUB_APPROVAL.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#detailBtn': { click: 'onDetail' },
        '#apprBtn':   { click: 'onDetail' },
        '#rejBtn':    { click: 'onReject' },
        '#introBtn':  { click: 'onIntro' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_APPROVAL.controller.MyController.loadList();
    },

    onDetail: function () {
        var rec = HUB_APPROVAL.controller.MyGridController.pickOne();
        if (!rec) { return; }
        HUB_APPROVAL.controller.MyGridController.openDetail(rec);
    },

    onReject: function () {
        var rec = HUB_APPROVAL.controller.MyGridController.pickOne();
        if (!rec) { return; }

        // 반려는 의견이 필수다. 상세 팝업의 처리의견란으로 보낸다.
        HUB_APPROVAL.controller.MyGridController.openDetail(rec);
        HubUtil.toast('반려 의견을 입력한 뒤 [반려] 를 누르세요.');
    },

    onIntro: function () {
        var rec = HUB_APPROVAL.controller.MyGridController.pickOne();
        if (!rec) { return; }

        var stat = rec.get('STAT_CD');
        if (stat !== 'APR' && stat !== 'INTRO') {
            Ext.Msg.alert('확인', '승인된 소싱요청만 공급사 소개요청이 가능합니다.');
            return;
        }
        HUB_APPROVAL.controller.MyGridController.openIntro(rec);
    },

    onClear: function () {
        var set = function (id, v) {
            var c = Ext.getCmp(id);
            if (c) { c.setValue(v); }
        };
        set('V_DT_FR', Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
        set('V_DT_TO', new Date());
        set('V_STAT_CD', 'REQ');
        set('V_KEYWORD', '');

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_APPROVAL.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_APPROVAL.controller.MyController.loadList();
        }
    }
});
