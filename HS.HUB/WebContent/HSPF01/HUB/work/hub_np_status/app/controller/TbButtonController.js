/*
 * 신규 제품 제안 현황 - 툴바 액션 (조회 전용)
 */
Ext.define('HUB_NP_STATUS.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#detailBtn': { click: 'onDetail' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_NP_STATUS.controller.MyController.loadList();
    },

    onDetail: function () {
        var rec = HUB_NP_STATUS.controller.MyGridController.pickOne();
        if (!rec) { return; }
        HUB_NP_STATUS.controller.MyGridController.openDetail(rec);
    },

    onClear: function () {
        var set = function (id, v) {
            var c = Ext.getCmp(id);
            if (c) { c.setValue(v); }
        };
        set('V_DT_FR', Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
        set('V_DT_TO', new Date());
        set('V_STAT_CD', 'T');
        set('V_CAT_CD', 'T');
        set('V_KEYWORD', '');

        var grid = Ext.getCmp('myGrid');
        if (grid && grid.clearFilters) { grid.clearFilters(); }

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_NP_STATUS.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_NP_STATUS.controller.MyController.loadList();
        }
    }
});
