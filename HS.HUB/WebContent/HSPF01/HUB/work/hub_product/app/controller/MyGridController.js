/*
 * 제품소개 및 제안 - 그리드 상호작용
 */
Ext.define('HUB_PRODUCT.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        /*
         * 공급사  : TMP 만 수정/삭제/제출
         * 사내    : SUB 는 평가시작/채택/반려, EVAL 은 채택/반려
         *           ADP/REJ 는 조회만
         */
        applyButtonState: function (rec) {
            var set = function (id, on) {
                var b = Ext.getCmp(id);
                if (b) { b.setDisabled(!on); }
            };

            if (!rec) {
                set('detailBtn', false);
                set('delBtn', false);
                set('submitBtn', false);
                set('evalBtn', false);
                set('adoptBtn', false);
                set('rejBtn', false);
                return;
            }

            var stat = rec.get('STAT_CD');
            var internal = HubUtil.isInternal();

            set('detailBtn', true);

            if (internal) {
                set('evalBtn', stat === 'SUB');
                set('adoptBtn', stat === 'SUB' || stat === 'EVAL');
                set('rejBtn', stat === 'SUB' || stat === 'EVAL');
            } else {
                var editable = (rec.get('EDITABLE_YN') === 'Y');
                set('delBtn', editable);
                set('submitBtn', editable);
            }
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

        openDetail: function (mode, rec) {
            var win = Ext.create('HUB_PRODUCT.view.WinDetail', {
                mode: mode,
                record: rec || null
            });
            win.onSaved = function () {
                HUB_PRODUCT.controller.MyController.loadList();
            };
            win.show();
        },

        openEval: function (rec) {
            var win = Ext.create('HUB_PRODUCT.view.WinEval', { record: rec });
            win.onDone = function () {
                HUB_PRODUCT.controller.MyController.loadList();
            };
            win.show();
        },

        /* 더블클릭 / 상세 버튼의 공통 진입점. 롤과 상태로 어느 팝업을 열지 정한다. */
        openFor: function (rec) {
            var C = HUB_PRODUCT.controller.MyGridController;

            if (HubUtil.isInternal()) {
                C.openEval(rec);
                return;
            }
            C.openDetail(rec.get('STAT_CD') === 'TMP' ? 'U' : 'V', rec);
        }
    },

    control: {
        '#myGrid': {
            selectionchange: 'onSelectionChange',
            itemdblclick: 'onItemDblClick'
        }
    },

    onSelectionChange: function (model, selected) {
        HUB_PRODUCT.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        HUB_PRODUCT.controller.MyGridController.openFor(rec);
    }
});
