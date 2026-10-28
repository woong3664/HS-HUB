/*
 * 소싱센터 - 그리드 상호작용
 *   선택 상태에 따른 툴바 버튼 활성화 규칙을 한 곳에 모았다.
 *   서버도 같은 규칙을 프로시저에서 다시 검증한다(화면 제어는 편의, 판정은 서버).
 */
Ext.define('HUB_SOURCING.controller.MyGridController', {
    extend: 'Ext.app.Controller',

    statics: {
        /*
         * 상태별 허용 액션
         *   TMP / REJ : 수정, 삭제, 승인요청
         *   REQ       : 요청취소
         *   APR/INTRO/CLS : 조회만
         * 본인이 등록한 건인지는 서버가 내려준 EDITABLE_YN 으로 판단한다.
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

            var stat = rec.get('STAT_CD');
            var mine = (rec.get('EDITABLE_YN') === 'Y');
            var isAdmin = HubUtil.isAdmin();
            var owner = (rec.get('REQ_USR_ID') || '') === (HubUtil.ctx().usrId || '').toUpperCase();

            var canEdit = mine || (isAdmin && (stat === 'TMP' || stat === 'REJ'));
            var canCancel = (stat === 'REQ') && (owner || isAdmin);

            set('editBtn', canEdit);
            set('delBtn', canEdit);
            set('submitBtn', canEdit);
            set('cancelBtn', canCancel);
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

        /* 등록/수정 팝업 열기 */
        openDetail: function (mode, rec) {
            var win = Ext.create('HUB_SOURCING.view.WinDetail', {
                mode: mode,
                record: rec || null
            });
            win.onSaved = function () {
                HUB_SOURCING.controller.MyController.loadList();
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
        HUB_SOURCING.controller.MyGridController.applyButtonState(
            selected && selected.length ? selected[0] : null
        );
    },

    onItemDblClick: function (view, rec) {
        var stat = rec.get('STAT_CD');
        var editable = (rec.get('EDITABLE_YN') === 'Y') ||
            (HubUtil.isAdmin() && (stat === 'TMP' || stat === 'REJ'));

        // 편집 불가 건도 내용은 볼 수 있게 조회모드로 연다.
        HUB_SOURCING.controller.MyGridController.openDetail(editable ? 'U' : 'V', rec);
    }
});
