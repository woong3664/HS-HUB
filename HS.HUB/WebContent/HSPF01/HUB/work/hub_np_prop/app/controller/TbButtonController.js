/*
 * 신규 제품 제안 - 툴바 액션
 *   쓰기 동작은 모두 HubUtil.action 을 거친다.
 */
Ext.define('HUB_NP_PROP.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':    { click: 'onSelect' },
        '#newBtn':    { click: 'onNew' },
        '#editBtn':   { click: 'onEdit' },
        '#delBtn':    { click: 'onDelete' },
        '#submitBtn': { click: 'onSubmit' },
        '#cancelBtn': { click: 'onCancelSub' },
        '#clrBtn':    { click: 'onClear' },
        '#clsBtn':    { click: 'onClose' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_NP_PROP.controller.MyController.loadList();
    },

    onNew: function () {
        HUB_NP_PROP.controller.MyGridController.openDetail('I', null);
    },

    onEdit: function () {
        var rec = HUB_NP_PROP.controller.MyGridController.pickOne();
        if (!rec) { return; }

        if (rec.get('EDITABLE_YN') !== 'Y') {
            Ext.Msg.alert('확인', '작성중 또는 미접수 상태만 수정할 수 있습니다.');
            return;
        }
        HUB_NP_PROP.controller.MyGridController.openDetail('U', rec);
    },

    onDelete: function () {
        var rec = HUB_NP_PROP.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_NP_PROP.jsp',
            confirm: '[' + rec.get('NP_NO') + '] 을(를) 삭제하시겠습니까?',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'D',
                V_NP_NO: rec.get('NP_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_NP_PROP.controller.MyController.loadList();
            }
        });
    },

    onSubmit: function () {
        var rec = HUB_NP_PROP.controller.MyGridController.pickOne();
        if (!rec) { return; }

        if (!rec.get('PROD_NM')) {
            Ext.Msg.alert('확인', '제품명이 없는 제안은 제출할 수 없습니다.');
            return;
        }

        HubUtil.action({
            url: 'sql/HUB_NP_PROP.jsp',
            confirm: '[' + rec.get('NP_NO') + '] 을(를) 구매팀에 제출하시겠습니까?<br>' +
                     '<span style="color:#74819a">제출 후에는 구매팀 접수 판단 전까지 내용과 첨부를 변경할 수 없습니다.' +
                     (rec.get('FILE_CNT') > 0 ? '' :
                        '<br><b style="color:#d33a3a">첨부서류(MSDS / TDS / COA)가 없습니다.</b>') +
                     '</span>',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'SUBMIT',
                V_NP_NO: rec.get('NP_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_NP_PROP.controller.MyController.loadList();
            }
        });
    },

    onCancelSub: function () {
        var rec = HUB_NP_PROP.controller.MyGridController.pickOne();
        if (!rec) { return; }

        HubUtil.action({
            url: 'sql/HUB_NP_PROP.jsp',
            confirm: '[' + rec.get('NP_NO') + '] 제출을 취소하고 작성중으로 되돌리시겠습니까?',
            mask: Ext.getCmp('myGrid'),
            params: {
                V_TYPE: 'CANCEL',
                V_NP_NO: rec.get('NP_NO'),
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                HUB_NP_PROP.controller.MyController.loadList();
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

        var grid = Ext.getCmp('myGrid');
        if (grid && grid.clearFilters) { grid.clearFilters(); }

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_NP_PROP.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_NP_PROP.controller.MyController.loadList();
        }
    }
});
