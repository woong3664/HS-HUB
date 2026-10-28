/*
 * 승인관리 - 그리드 상호작용
 */
Ext.define('HUB_APPROVAL.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        /*
         * 상태별 허용 액션
         *   REQ         : 승인, 반려
         *   APR / INTRO : 공급사 소개요청
         *   REJ / CLS   : 조회만
         */
        applyButtonState: function (rec) {
            var set = function (id, on) {
                var b = Ext.getCmp(id);
                if (b) { b.setDisabled(!on); }
            };

            if (!rec) {
                set('detailBtn', false);
                set('apprBtn', false);
                set('rejBtn', false);
                set('introBtn', false);
                return;
            }

            var stat = rec.get('STAT_CD');
            set('detailBtn', true);
            set('apprBtn', stat === 'REQ');
            set('rejBtn', stat === 'REQ');
            set('introBtn', stat === 'APR' || stat === 'INTRO');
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
            var win = Ext.create('HUB_APPROVAL.view.WinDetail', { record: rec });
            win.onDone = function () {
                HUB_APPROVAL.controller.MyController.loadList();
            };
            win.show();
        },

        openIntro: function (rec) {
            var win = Ext.create('HUB_APPROVAL.view.WinIntro', { record: rec });
            win.onDone = function () {
                HUB_APPROVAL.controller.MyController.loadList();
            };
            win.show();
        }
    },

    control: {
        '#myGrid': {
            selectionchange: 'onSelectionChange',
            itemdblclick: 'onItemDblClick'
        }
    },

    onSelectionChange: function (model, selected) {
        HUB_APPROVAL.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        HUB_APPROVAL.controller.MyGridController.openDetail(rec);
    }
});
