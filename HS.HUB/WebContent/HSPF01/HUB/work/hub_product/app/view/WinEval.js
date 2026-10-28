/*
 * 제안 평가 처리 팝업 (사내 - 구매팀/기술팀)
 *
 *   R3 의 'AI 기술 검토' 박스에 대응하는 실무 화면이다.
 *   평가시작 / 채택 / 반려 세 액션을 한 곳에서 처리하고, 반려는 의견을 강제한다.
 */
Ext.define('HUB_PRODUCT.view.WinEval', {
    extend: 'Ext.window.Window',
    alias: 'widget.wineval',

    requires: [
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Display',
        'Ext.form.field.TextArea',
        'Ext.grid.Panel',
        'Ext.grid.column.Action'
    ],

    cls: 'hub-win',
    title: '제안 평가',
    modal: true,
    width: 860,
    height: 700,
    layout: 'fit',
    closeAction: 'destroy',

    config: {
        record: null
    },

    initComponent: function () {
        var me = this;

        me.items = [{
            xtype: 'form',
            bodyPadding: 14,
            scrollable: true,
            defaults: { labelWidth: 90 },
            items: [
                {
                    xtype: 'fieldset',
                    title: '제안 내용',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'PROP_NO', fieldLabel: '제안번호', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'STAT_NM', fieldLabel: '상태',     labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'PROD_NM', fieldLabel: '제품명' },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'BP_NM',  fieldLabel: '공급사', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MAKER',  fieldLabel: '제조사', labelWidth: 60, width: 240 },
                                { xtype: 'displayfield', name: 'ORIGIN', fieldLabel: '원산지', labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'PRC_DISP',  fieldLabel: '단가',     labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MOQ_DISP',  fieldLabel: 'MOQ',      labelWidth: 60, width: 240 },
                                { xtype: 'displayfield', name: 'LEAD_DISP', fieldLabel: '리드타임', labelWidth: 70, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'MODEL_NO',  fieldLabel: '모델/규격' },
                        { xtype: 'displayfield', name: 'PROP_DESC', fieldLabel: '제안내용' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '연관 소싱요청',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'SRC_INFO', fieldLabel: '소싱건' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '첨부서류',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'grid',
                            itemId: 'fileGrid',
                            cls: 'hub-grid',
                            height: 150,
                            store: 'FileStore',
                            header: false,
                            columnLines: true,
                            viewConfig: {
                                emptyText: '<div style="padding:18px;text-align:center;color:#74819a">첨부된 서류가 없습니다.</div>',
                                deferEmptyText: false
                            },
                            columns: [
                                { dataIndex: 'TYPE_NM', text: '구분', width: 80, align: 'center' },
                                { dataIndex: 'FILE_NAME', text: '파일명', flex: 1, minWidth: 220 },
                                {
                                    dataIndex: 'FILE_SIZE', text: '크기', width: 90, align: 'right',
                                    renderer: function (v) { return v ? Ext.util.Format.fileSize(v) : ''; }
                                },
                                { dataIndex: 'INSRT_DT', text: '등록일시', width: 130, align: 'center' },
                                {
                                    xtype: 'actioncolumn', text: '다운', width: 50, align: 'center',
                                    items: [{
                                        glyph: 'xf019@FontAwesome',
                                        tooltip: '다운로드',
                                        handler: function (view, ri, ci, item, e, rec) {
                                            view.up('window').doDownload(rec);
                                        }
                                    }]
                                }
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'evalSet',
                    title: '평가 의견',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'V_COMMENT',
                            fieldLabel: '평가의견',
                            height: 100,
                            maxLength: 1000,
                            enforceMaxLength: true,
                            emptyText: '반려 시 의견은 필수입니다. 기술 검토 결과, 원가 영향, 추가 확인 필요사항 등'
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'doneSet',
                    title: '기존 평가 이력',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'EVAL_INFO', fieldLabel: '평가자' },
                        { xtype: 'displayfield', name: 'EVAL_COMMENT_DISP', fieldLabel: '이전 의견' }
                    ]
                }
            ]
        }];

        me.buttons = [
            {
                text: '평가시작',
                itemId: 'winEvalBtn',
                width: 100,
                handler: function (b) { b.up('window').doAction('EVAL'); }
            },
            {
                text: '채택',
                itemId: 'winAdoptBtn',
                width: 100,
                cls: 'hub-btn-ok',
                handler: function (b) { b.up('window').doAction('ADP'); }
            },
            {
                text: '반려',
                itemId: 'winRejBtn',
                width: 100,
                cls: 'hub-btn-danger',
                handler: function (b) { b.up('window').doAction('REJ'); }
            },
            {
                text: '닫기',
                width: 90,
                handler: function (b) { b.up('window').close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var rec = me.getRecord();
        if (!rec) { return; }

        var form = me.down('form');
        var enc = Ext.String.htmlEncode;

        me.setTitle('제안 평가 - ' + rec.get('PROP_NO'));

        var prc = rec.get('UNIT_PRC');
        var moq = rec.get('MOQ');
        var lead = rec.get('LEAD_TIME');

        form.getForm().setValues({
            PROP_NO: rec.get('PROP_NO'),
            STAT_NM: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            PROD_NM: enc(rec.get('PROD_NM') || ''),
            BP_NM: enc(rec.get('BP_NM') || ''),
            MAKER: enc(rec.get('MAKER') || ''),
            ORIGIN: enc(rec.get('ORIGIN') || ''),
            PRC_DISP: (prc === null || prc === '' || prc === undefined)
                ? '-' : HubUtil.num(prc) + ' ' + enc(rec.get('CURR_CD') || ''),
            MOQ_DISP: (moq === null || moq === '' || moq === undefined)
                ? '-' : HubUtil.num(moq) + ' ' + enc(rec.get('UOM') || ''),
            LEAD_DISP: (lead === null || lead === '' || lead === undefined) ? '-' : lead + '일',
            MODEL_NO: enc(rec.get('MODEL_NO') || ''),
            PROP_DESC: enc(rec.get('PROP_DESC') || '').replace(/\n/g, '<br>'),
            SRC_INFO: rec.get('SRC_NO')
                ? enc('[' + rec.get('SRC_NO') + '] ' + (rec.get('SRC_TITLE') || ''))
                : '자발적 제안 (연관 소싱건 없음)',
            EVAL_INFO: enc((rec.get('EVAL_USR_NM') || '') + ' ' + (rec.get('EVAL_DT') || '')),
            EVAL_COMMENT_DISP: enc(rec.get('EVAL_COMMENT') || '').replace(/\n/g, '<br>')
        });

        if (rec.get('EVAL_DT')) {
            form.down('#doneSet').show();
        }

        /* 평가시작은 검토대기(SUB) 에서만 의미가 있다. */
        var stat = rec.get('STAT_CD');
        if (stat !== 'SUB') {
            me.down('#winEvalBtn').hide();
        }
        // 이미 종결된 제안은 액션을 없앤다.
        if (stat === 'ADP' || stat === 'REJ') {
            Ext.each([me.down('#winEvalBtn'), me.down('#winAdoptBtn'), me.down('#winRejBtn')], function (b) {
                if (b) { b.hide(); }
            });
            form.down('#evalSet').hide();
        }

        /* 첨부는 평가 근거다. 반드시 볼 수 있어야 한다. */
        var store = Ext.getStore('FileStore');
        store.load({
            params: { V_PROP_NO: rec.get('PROP_NO') },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    },

    onDone: Ext.emptyFn,

    doDownload: function (fileRec) {
        var me = this;
        var rec = me.getRecord();
        var url = 'sql/HUB_PRODUCT_FILE.jsp' +
            '?V_TYPE=DOWN' +
            '&V_PROP_NO=' + encodeURIComponent(rec.get('PROP_NO')) +
            '&V_TYPE_CD=' + encodeURIComponent(fileRec.get('TYPE_CD')) +
            '&V_SEQ=' + encodeURIComponent(fileRec.get('SEQ'));
        window.location.href = url;
    },

    doAction: function (type) {
        var me = this;
        var rec = me.getRecord();
        var form = me.down('form');
        var comment = (form.getForm().getValues().V_COMMENT || '').trim();

        if (type === 'REJ' && comment.length === 0) {
            Ext.Msg.alert('확인', '반려 의견을 입력하세요.');
            form.down('[name=V_COMMENT]').focus();
            return;
        }

        var msg = {
            EVAL: '평가를 시작하시겠습니까?',
            ADP: '[' + rec.get('PROD_NM') + '] 제안을 채택하시겠습니까?',
            REJ: '[' + rec.get('PROD_NM') + '] 제안을 반려하시겠습니까?'
        }[type];

        HubUtil.action({
            url: 'sql/HUB_PRODUCT.jsp',
            confirm: msg,
            mask: me,
            params: {
                V_TYPE: type,
                V_PROP_NO: rec.get('PROP_NO'),
                V_COMMENT: comment,
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                me.onDone();
                me.close();
            }
        });
    }
});
