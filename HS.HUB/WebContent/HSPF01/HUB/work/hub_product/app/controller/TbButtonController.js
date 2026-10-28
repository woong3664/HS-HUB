/*
 * 제품소개 및 제안 - 툴바 액션
 */
Ext.define('HUB_PRODUCT.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#detailBtn': { click: 'onDetail' },
        '#newBtn':    { click: 'onNew' },
        '#delBtn':    { click: 'onDelete' },
        '#submitBtn': { click: 'onSubmit' },
        '#evalBtn':   { click: 'onEval' },
        '#adoptBtn':  { click: 'onEval' },
        '#rejBtn':    { click: 'onEval' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_PRODUCT.controller.MyController.loadList();
    },

    onDetail: function () {
        var rec = HUB_PRODUCT.controller.MyGridController.pickOne();
        if (!rec) { return; }
        HUB_PRODUCT.controller.MyGridController.openFor(rec);
    },

    onNew: function () {
        HUB_PRODUCT.controller.MyGridController.openDetail('I', null);
    },

    onDelete: function () {
        var rec = HUB_PRODUCT.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_PRODUCT.jsp',
            confirm: '[' + rec.get('PROP_NO') + '] 제안을 삭제하시겠습니까?',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'D',
                V_PROP_NO: rec.get('PROP_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_PRODUCT.controller.MyController.loadList();
            }
        });
    },

    onSubmit: function () {
        var rec = HUB_PRODUCT.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_PRODUCT.jsp',
            confirm: '[' + rec.get('PROP_NO') + '] 제안을 제출하시겠습니까?<br>' +
                     '<span style="color:#74819a">제출 후에는 내용과 첨부를 변경할 수 없습니다.</span>',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'SUBMIT',
                V_PROP_NO: rec.get('PROP_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_PRODUCT.controller.MyController.loadList();
            }
        });
    },

    /*
     * 평가시작/채택/반려는 모두 평가 팝업으로 보낸다.
     * 첨부(MSDS/TDS/COA)를 보지 않고 채택/반려하는 흐름을 만들지 않기 위해서다.
     */
    onEval: function () {
        var rec = HUB_PRODUCT.controller.MyGridController.pickOne();
        if (!rec) { return; }

        var stat = rec.get('STAT_CD');
        if (stat !== 'SUB' && stat !== 'EVAL') {
            Ext.Msg.alert('확인', '검토대기 또는 평가진행 상태만 처리할 수 있습니다.');
            return;
        }
        HUB_PRODUCT.controller.MyGridController.openEval(rec);
    },

    onClear: function () {
        var set = function (id, v) {
            var c = Ext.getCmp(id);
            if (c) { c.setValue(v); }
        };
        set('V_DT_FR', Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
        set('V_DT_TO', new Date());
        set('V_STAT_CD', 'T');
        set('V_SRC_NO', '');
        set('V_KEYWORD', '');

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_PRODUCT.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_PRODUCT.controller.MyController.loadList();
        }
    }
});
