/*
 * 거래처(공급사) 검색 팝업
 *   더블클릭 또는 [선택] 으로 onPick(record) 를 부른다.
 */
Ext.define('HUB_USER.view.WinBp', {
    extend: 'Ext.window.Window',
    alias: 'widget.winbp',

    requires: [
        'HUB_USER.store.BpStore',
        'Ext.grid.Panel',
        'Ext.form.field.Text'
    ],

    cls: 'hub-win',
    title: '공급사 검색',
    modal: true,
    width: 620,
    height: 480,
    layout: 'fit',
    closeAction: 'destroy',

    initComponent: function () {
        var me = this;

        me.items = [{
            xtype: 'grid',
            itemId: 'bpGrid',
            cls: 'hub-grid',
            columnLines: true,
            store: Ext.create('HUB_USER.store.BpStore'),
            viewConfig: {
                emptyText: '<div style="padding:30px;text-align:center;color:#74819a">거래처코드 / 거래처명 / 사업자번호로 검색하세요.</div>',
                deferEmptyText: false
            },
            tbar: [
                {
                    xtype: 'textfield',
                    itemId: 'bpKeyword',
                    flex: 1,
                    emptyText: '거래처코드 / 거래처명 / 사업자번호',
                    listeners: {
                        specialkey: function (f, e) {
                            if (e.getKey() === e.ENTER) { me.search(); }
                        }
                    }
                },
                {
                    xtype: 'button',
                    text: '검색',
                    width: 80,
                    glyph: 'xf002@FontAwesome',
                    handler: function () { me.search(); }
                }
            ],
            columns: [
                { dataIndex: 'BP_CD', text: '거래처', width: 80, align: 'center' },
                { dataIndex: 'BP_NM', text: '거래처명', flex: 1 },
                { dataIndex: 'BP_REGNO', text: '사업자번호', width: 120, align: 'center' },
                { dataIndex: 'USR_CNT', text: '기존계정', width: 80, align: 'center' }
            ],
            listeners: {
                itemdblclick: function (v, rec) { me.pick(rec); }
            }
        }];

        me.buttons = [
            {
                text: '선택',
                width: 90,
                cls: 'hub-btn-ok',
                handler: function () {
                    var sel = me.down('#bpGrid').getSelection();
                    if (!sel || !sel.length) {
                        Ext.Msg.alert('확인', '거래처를 선택하세요.');
                        return;
                    }
                    me.pick(sel[0]);
                }
            },
            {
                text: '닫기',
                width: 90,
                handler: function () { me.close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        this.callParent(arguments);
        this.down('#bpKeyword').focus(false, 200);
    },

    search: function () {
        var kw = (this.down('#bpKeyword').getValue() || '').trim();
        if (kw.length < 2) {
            Ext.Msg.alert('확인', '검색어를 2자 이상 입력하세요.');
            return;
        }
        var store = this.down('#bpGrid').getStore();
        store.load({
            params: { V_KEYWORD: kw },
            callback: function (records, operation, success) {
                if (!HubUtil.afterLoad(store, success, operation)) {
                    store.removeAll();
                }
            }
        });
    },

    onPick: Ext.emptyFn,

    pick: function (rec) {
        this.onPick(rec);
        this.close();
    }
});
