/*
 * 신규제품 승인 관리 - 그리드 상호작용
 */
Ext.define('HUB_NP_APPROVAL.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        /*
         * 상태별 허용 액션
         *   구매팀 : SUB 는 접수, 미접수
         *   기술팀 : RCV 는 승인, 미승인
         *   그 외  : 조회만
         * 롤에 없는 버튼은 onLaunch 에서 이미 감췄다. 여기서는 활성만 정한다.
         */
        applyButtonState: function (rec) {
            var set = function (id, on) {
                var b = Ext.getCmp(id);
                if (b) { b.setDisabled(!on); }
            };

            if (!rec) {
                set('detailBtn', false);
                set('rcvBtn', false);
                set('retBtn', false);
                set('aprBtn', false);
                set('rejBtn', false);
                return;
            }

            var stat = rec.get('STAT_CD');
            var tech = HubUtil.isTech();

            set('detailBtn', true);
            set('rcvBtn', !tech && stat === 'SUB');
            set('retBtn', !tech && stat === 'SUB');
            set('aprBtn', tech && stat === 'RCV');
            set('rejBtn', tech && stat === 'RCV');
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
            var win = Ext.create('HUB_NP_APPROVAL.view.WinDetail', { record: rec });
            win.onDone = function () {
                HUB_NP_APPROVAL.controller.MyController.loadList();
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
        HUB_NP_APPROVAL.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        HUB_NP_APPROVAL.controller.MyGridController.openDetail(rec);
    }
});
