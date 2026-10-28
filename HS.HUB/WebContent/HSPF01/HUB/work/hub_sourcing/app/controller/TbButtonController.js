/*
 * 소싱센터 - 툴바 액션
 *   쓰기 동작은 모두 HubUtil.action 을 거친다.
 *   확인창 / 마스킹 / 실패 안내 / 세션만료 처리가 한 경로로 모인다.
 */
Ext.define('HUB_SOURCING.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#newBtn':    { click: 'onNew' },
        '#editBtn':   { click: 'onEdit' },
        '#delBtn':    { click: 'onDelete' },
        '#submitBtn': { click: 'onSubmit' },
        '#cancelBtn': { click: 'onCancelReq' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_SOURCING.controller.MyController.loadList();
    },

    onNew: function () {
        HUB_SOURCING.controller.MyGridController.openDetail('I', null);
    },

    onEdit: function () {
        var rec = HUB_SOURCING.controller.MyGridController.pickOne();
        if (!rec) { return; }

        var stat = rec.get('STAT_CD');
        if (stat !== 'TMP' && stat !== 'REJ') {
            Ext.Msg.alert('확인', '임시저장 또는 반려 상태만 수정할 수 있습니다.');
            return;
        }
        HUB_SOURCING.controller.MyGridController.openDetail('U', rec);
    },

    onDelete: function () {
        var rec = HUB_SOURCING.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_SOURCING.jsp',
            confirm: '[' + rec.get('SRC_NO') + '] 을(를) 삭제하시겠습니까?',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'D',
                V_SRC_NO: rec.get('SRC_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_SOURCING.controller.MyController.loadList();
            }
        });
    },

    onSubmit: function () {
        var rec = HUB_SOURCING.controller.MyGridController.pickOne();
        if (!rec) { return; }

        if (!rec.get('TITLE')) {
            Ext.Msg.alert('확인', '제목이 없는 요청은 승인요청할 수 없습니다.');
            return;
        }

        HubUtil.action({
            url: 'sql/HUB_SOURCING.jsp',
            confirm: '[' + rec.get('SRC_NO') + '] 을(를) 구매팀에 승인요청하시겠습니까?<br>' +
                     '<span style="color:#74819a">요청 후에는 승인/반려 처리 전까지 수정할 수 없습니다.</span>',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'SUBMIT',
                V_SRC_NO: rec.get('SRC_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_SOURCING.controller.MyController.loadList();
            }
        });
    },

    onCancelReq: function () {
        var rec = HUB_SOURCING.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_SOURCING.jsp',
            confirm: '[' + rec.get('SRC_NO') + '] 승인요청을 취소하고 임시저장으로 되돌리시겠습니까?',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'CANCEL',
                V_SRC_NO: rec.get('SRC_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_SOURCING.controller.MyController.loadList();
            }
        });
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

        // 검색조건과 함께 그리드 컬럼 필터(요청자 등)도 같이 푼다.
        // clearFilters 는 gridfilters 플러그인이 init 에서 그리드에 붙여준다.
        var grid = Ext.getCmp('myGrid');
        if (grid && grid.clearFilters) { grid.clearFilters(); }

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_SOURCING.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_SOURCING.controller.MyController.loadList();
        }
    }
});
