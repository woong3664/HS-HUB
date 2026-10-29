/*
 * 사용자 관리 - 툴바 액션
 */
Ext.define('HUB_USER.controller.TbButtonController', {
    extend: 'Ext.app.Controller',

    stores: ['MyStore'],

    control: {
        '#selBtn':     { click: 'onSelect' },
        '#addBtn':     { click: 'onAdd' },
        '#editBtn':    { click: 'onEdit' },
        '#resetPwBtn': { click: 'onResetPw' },
        '#clrBtn':     { click: 'onClear' },
        '#clsBtn':     { click: 'onClose' },
        '#xlsxDown':   { click: 'onExcel' },
        '#V_GRP':      { select: 'onSelect' },
        '#V_USE_YN':   { select: 'onSelect' },
        'mysearchform textfield[name=search_field]': { specialkey: 'onEnter' }
    },

    onSelect: function () {
        HUB_USER.controller.MyController.loadList();
    },

    onAdd: function () {
        HUB_USER.controller.MyGridController.openUser(null);
    },

    onEdit: function () {
        var rec = HUB_USER.controller.MyGridController.pickOne();
        if (!rec) { return; }
        HUB_USER.controller.MyGridController.openUser(rec);
    },

    onResetPw: function () {
        var rec = HUB_USER.controller.MyGridController.pickOne();
        if (!rec) { return; }

        var usrId = rec.get('USR_ID');
        HubUtil.action({
            url: 'sql/HUB_USER.jsp',
            mask: Ext.getCmp('myGrid'),
            confirm: '[' + Ext.String.htmlEncode(usrId) + ' ' + Ext.String.htmlEncode(rec.get('USR_NM') || '') +
                '] 의 비밀번호를 초기화하시겠습니까?<br>' +
                '<span style="color:#74819a">기존 비밀번호로는 더 이상 로그인할 수 없습니다.</span>',
            successMsg: false,
            params: { V_TYPE: 'RESET_PW', V_USR_ID: usrId },
            success: function (res) {
                HUB_USER.controller.MyController.showTempPw(usrId, res.tempPw, '비밀번호가 초기화되었습니다.');
                HUB_USER.controller.MyController.loadList(usrId);
            }
        });
    },

    onClear: function () {
        var set = function (id, v) {
            var c = Ext.getCmp(id);
            if (c) { c.setValue(v); }
        };
        set('V_GRP', 'ALL');
        set('V_USE_YN', 'Y');
        set('V_KEYWORD', '');

        Ext.getStore('MyStore').removeAll();
        var cnt = Ext.getCmp('gridCnt');
        if (cnt) { cnt.setHtml('0 건'); }
        HUB_USER.controller.MyGridController.applyButtonState(null);
    },

    onClose: function () {
        HubUtil.closeTab();
    },

    onExcel: function (btn) {
        var grid = Ext.getCmp('myGrid');
        if (!grid.getStore().getCount()) {
            Ext.Msg.alert('확인', '내려받을 데이터가 없습니다.');
            return;
        }
        grid.saveDocumentAs(Ext.apply({
            title: '사용자 관리',
            fileName: '사용자관리_' + Ext.Date.format(new Date(), 'Ymd') + '.' + btn.cfg.ext
        }, btn.cfg));
    },

    onEnter: function (field, e) {
        if (e.getKey() === e.ENTER) {
            HUB_USER.controller.MyController.loadList();
        }
    }
});
