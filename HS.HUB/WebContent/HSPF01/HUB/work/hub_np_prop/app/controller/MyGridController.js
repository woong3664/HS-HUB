/*
 * 신규 제품 제안 - 그리드 상호작용
 *   선택 상태에 따른 툴바 버튼 활성화 규칙을 한 곳에 모았다.
 *   서버도 같은 규칙을 프로시저에서 다시 검증한다(화면 제어는 편의, 판정은 서버).
 */
Ext.define('HUB_NP_PROP.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        /*
         * 상태별 허용 액션
         *   TMP / RET : 수정, 삭제, 제출   (RET = 구매팀 미접수. 보완 후 재제출)
         *   SUB       : 제출취소           (구매팀 접수 전까지)
         *   RCV/APR/REJ : 조회만
         * 자사 건인지는 서버가 내려준 EDITABLE_YN 으로 판단한다.
         */
        applyButtonState: function (rec) {
            var set = function (id, on) {
                var b = Ext.getCmp(id);
                if (b) { b.setDisabled(!on); }
            };

            if (!rec) {
                set('editBtn', false);
                set('delBtn', false);
                set('submitBtn', false);
                set('cancelBtn', false);
                return;
            }

            var editable = (rec.get('EDITABLE_YN') === 'Y');

            set('editBtn', editable);
            set('delBtn', editable);
            set('submitBtn', editable);
            set('cancelBtn', rec.get('STAT_CD') === 'SUB');
        },

        /* 선택된 1건을 돌려준다. 없으면 안내하고 null. */
        pickOne: function () {
            var grid = Ext.getCmp('myGrid');
            var sel = grid ? grid.getSelection() : [];
            if (!sel || sel.length === 0) {
                Ext.Msg.alert('확인', '대상을 선택하세요.');
                return null;
            }
            return sel[0];
        },

        /* 작성/수정 팝업 열기 */
        openDetail: function (mode, rec) {
            var win = Ext.create('HUB_NP_PROP.view.WinDetail', {
                mode: mode,
                record: rec || null
            });
            win.onSaved = function () {
                HUB_NP_PROP.controller.MyController.loadList();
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
        HUB_NP_PROP.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        // 편집 불가 건도 내용과 판단 결과는 볼 수 있게 조회모드로 연다.
        HUB_NP_PROP.controller.MyGridController.openDetail(
            rec.get('EDITABLE_YN') === 'Y' ? 'U' : 'V', rec);
    }
});
