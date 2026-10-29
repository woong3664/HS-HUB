/*
 * 사용자 관리 - 그리드 상호작용
 */
Ext.define('HUB_USER.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        applyButtonState: function (rec) {
            var set = function (id, on) {
                var b = Ext.getCmp(id);
                if (b) { b.setDisabled(!on); }
            };
            set('editBtn', !!rec);
            set('resetPwBtn', !!rec);
        },

        pickOne: function () {
            var grid = Ext.getCmp('myGrid');
            var sel = grid ? grid.getSelection() : [];
            if (!sel || sel.length === 0) {
                Ext.Msg.alert('확인', '사용자를 선택하세요.');
                return null;
            }
            return sel[0];
        },

        /* rec 가 없으면 계정 추가 */
        openUser: function (rec) {
            var win = Ext.create('HUB_USER.view.WinUser', { record: rec || null });
            win.onDone = function (usrId) {
                HUB_USER.controller.MyController.loadList(usrId);
            };
            win.show();
            return win;
        }
    },

    control: {
        '#myGrid': {
            selectionchange: 'onSelectionChange',
            itemdblclick: 'onItemDblClick'
        }
    },

    onSelectionChange: function (model, selected) {
        HUB_USER.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        HUB_USER.controller.MyGridController.openUser(rec);
    }
});
