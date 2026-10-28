/*
 * 신규 제품 제안 현황 - 그리드 상호작용
 *   조회 전용 화면이라 상태 전이 버튼은 없다. 상세 버튼만 선택에 따라 켠다.
 */
Ext.define('HUB_NP_STATUS.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        applyButtonState: function (rec) {
            var b = Ext.getCmp('detailBtn');
            if (b) { b.setDisabled(!rec); }
        },

        pickOne: function () {
            var grid = Ext.getCmp('myGrid');
            var sel = grid ? grid.getSelection() : [];
            if (!sel || sel.length === 0) {
                Ext.Msg.alert('확인', '대상을 선택하세요.');
                return null;
            }
            return sel[0];
        },

        openDetail: function (rec) {
            Ext.create('HUB_NP_STATUS.view.WinDetail', { record: rec }).show();
        }
    },

    control: {
        '#myGrid': {
            selectionchange: 'onSelectionChange',
            itemdblclick: 'onItemDblClick'
        }
    },

    onSelectionChange: function (model, selected) {
        HUB_NP_STATUS.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        HUB_NP_STATUS.controller.MyGridController.openDetail(rec);
    }
});
