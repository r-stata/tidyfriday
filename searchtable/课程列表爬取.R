library(tidyverse)
library(httr)

# 内嵌的 favicon（128×128 PNG base64，对应 icon.svg）
favicon_data_uri <- "data:image/png;base64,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"

cookies = c(
  csrftoken = "BkH8VBLsUUJiN1w41FirgliSCFcJAVD8zdiVNqbAZYMHrz8av7iM0tp8xmw225xN",
  MEIQIA_TRACK_ID = "3LPh7u9nLBszqvB5ksWJSNZQAAd",
  MEIQIA_VISIT_ID = "3LPh7q2sNqwKf5XHJbw5dS5RoXc",
  Hm_lvt_64c33900b1f45b302e16a732efb245b6 = "1793366917,1793383808,1794643427,1794736021",
  `_clck` = "164110b^2^gbt^0^2444",
  Hm_lvt_8659756219f35439f2eecb18bd255656 = "1796577510,1796643711,1796651177,1796692973",
  HMACCOUNT = "F799D9102E45B06F",
  auid = "5b114c81eb2d425c80a902df006954d0",
  Hm_lpvt_8659756219f35439f2eecb18bd255656 = "1796693279",
  ds_auth = "eyJ1aWQiOjEwOTczNiwic2lkIjoiMDJiNzlqMWJkYmUxYjE2OGc0IiwicnQiOiJhNDg0YWU2ZTJhNTk0ZGE2YWZkNTk3ZjkyMDAxYzcyOSIsImV4cCI6MTc5Njc1OTIzMH0.UtYUJsgsAkGdBGnOez__itWPASS_fNF7AaGgb4jBJXQ",
  `ds-csrf-token` = "eyJpdiI6IlVuZXMxaDNhcWpEVktPOHFYaXFNakE9PSIsInZhbHVlIjoiSHpnMGdyaGxYeGxNdzQyUGJ5bkViYVlyNUF2MlBKeERMY2Fzd0Iwak1XaDhIdm80bjNIZ0g4RDdzS0lRMFNxNlltdGdcLzcxTzV1RUR3RTdKdlZ4Z0FBPT0iLCJtYWMiOiI0YTEyZDVjYzUzNGVmYjk4YTU4ODkyNTkwMGYzZWU0NGZlZjI1YjI1MDVlZDViYzdjN2RjZGM4MmMwZDI1YTcxIn0=",
  deprecated_duanshu_session = "eyJpdiI6IlBsWGhcL2FNMXZoSHdITDFITVl4c1wvZz09IiwidmFsdWUiOiJOb1FIeWc2NlNsUFRoMk5TNzZzdEdEUWExY1pEY2ZkOGpnUzBBYTI1U0trNkozZzBkQ3UyZ1BxMzdoUkJxRDJXWHJtb2djcGVGVTVHRWF1Y3JLS0FwQT09IiwibWFjIjoiMWUzYjQ5ZDYwYjgyYWQyZjQwZjQwMjIxOWRmMGU0ZTllYjdiZmE5MDkzODJmOGMyZmJkMTRiMDY5YmNmODU4ZSJ9",
  `_clsk` = "1yaogp9^1796738095402^51^1^q.clarity.ms/collect"
)

headers = c(
  accept = "application/json, text/plain, */*",
  `accept-language` = "zh-CN,zh;q=0.9,en;q=0.8",
  origin = "https://my.duanshu.com",
  priority = "u=1, i",
  referer = "https://my.duanshu.com/",
  `sec-ch-ua` = '"Chromium";v="158", "Not.A/Brand";v="24", "Google Chrome";v="158"',
  `sec-ch-ua-mobile` = "?0",
  `sec-ch-ua-platform` = '"macOS"',
  `sec-fetch-dest` = "empty",
  `sec-fetch-mode` = "cors",
  `sec-fetch-site` = "same-site",
  `user-agent` = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36",
  `x-shop` = "02b79j1bdbe1b168g4",
  `x-shop-platform` = "duanshu"
)

params = list(
  page = "1",
  status = 2, 
  count = "2000"
) 

res <- httr::GET(url = "https://api.duanshu.com/admin/content/course/lists", httr::add_headers(.headers=headers), query = params, httr::set_cookies(.cookies = cookies)) 

content(res) -> lst
lst$response$data %>% 
  transpose() %>% 
  as_tibble() %>%
  select(title, status, price, hashid) %>% 
  unnest() -> df

df 

lst$response$data %>% 
  transpose() %>% 
  as_tibble() %>% 
  select(title, status, price, hashid, create_time) %>% 
  unnest() %>% 
  mutate(create_time = ymd_hms(create_time)) %>% 
  filter(create_time >= ymd_hms("2026-12-07 00:00:00")) %>% 
  mutate(hashid = paste0("https://rstata.duanshu.com/#/course/", hashid)) %>% 
  rename(链接 = hashid) %>% 
  select(-create_time, -status, -price) %>% 
  set_names("标题", "链接") %>% 
  transmute(text = paste0("[", 标题, "](", 链接, ")")) %>% 
  write_csv("new.csv")

df %>% 
  mutate(class = case_when(
    price == "1000.00" ~ "数据资料",
    price == "999.00" ~ "课程",
    price == "1800.00" ~ "名师讲堂",
    price == "2800.00" ~ "名师讲堂",
    price == "0.00" ~ "数据资料",
    price == "1199.00" ~ "课程",
    price == "2880.00" ~ "名师讲堂",
    price == "3060.00" ~ "名师讲堂",
    price == "2400.00" ~ "名师讲堂",
    T ~ "课程"
  )) %>% 
  select(-price) %>% 
  filter(status != 0) %>% 
  select(-status) %>% 
  arrange(class) %>% 
  mutate(hashid = paste0("https://rstata.duanshu.com/#/course/", hashid)) %>% 
  rename(链接 = hashid) %>% 
  set_names("标题", "链接", "类别") -> df 

df
  
df %>% 
  writexl::write_xlsx("RStata 课程&数据列表raw.xlsx")

df %>% 
  write_csv("RStata 课程&数据列表raw.csv")

df

df %>% 
  arrange(标题) %>% 
  mutate(标题 = str_remove_all(标题, "名师讲堂｜"),
         标题 = str_replace_all(标题, "~", "～")) %>% 
  transmute(类别, text = paste0("[", 标题, "](", 链接, ")")) %>% 
  write_csv("RStata 课程&数据列表.csv")

df %>% 
  mutate(标题 = str_remove_all(标题, "名师讲堂｜"),
         标题 = str_replace_all(标题, "~", "～")) %>% 
  select(-类别) %>% 
  mutate(PC端链接 = str_replace_all(链接, "https://rstata.duanshu.com/#/course/", "https://rstata-pc.duanshu.com/course/detail/"),
         手机端链接 = paste0("<a target=\"_blank\" href=\"", 链接, "\">手机端链接</a>"),
         PC端链接 = paste0("<a target=\"_blank\" href=\"", PC端链接, "\">PC端链接</a>"),
         复制 = "<button class=\"dtcopy\" onclick=\"copyRow(this)\">复制</button>") %>% 
  DT::datatable(width = "100%", height = "400px",
                rownames = FALSE, # 去除表头
                filter = "top", # 在顶部添加过滤控件
                escape = F,
                extensions = 'Buttons',  # 启用 Buttons 扩展
                caption = htmltools::tags$caption(
                  style = "caption-side: top; text-align: center; font-size: 24px;",
                  "RStata 课程与图表数据库索引"  # 设置标题文本
                ),
                options = list(
                  columnDefs = list(
                    list(visible = FALSE, targets = c(1))  # 隐藏第2列（链接，索引从0开始）
                  ),
                  autoWidth = TRUE,
                  pageLength = 10, # 每页显示的数量
                  initComplete = htmlwidgets::JS(
                    "function(settings, json) {",
                    "$(this.api().table().container()).css({'font-family': 'SourceHanSerifSC-Medium'});",
                    "}"),
                  dom = 'Bfrtip',       # 定义控件布局（B 表示按钮）
                  buttons = list(
                    list(extend = 'csv', filename = 'RStata 课程与图表数据库索引',
                         text = '下载 CSV',
                         exportOptions = list(
                           columns = c(0, 1)  # 只导出第1、2列
                         )),
                    list(extend = 'excel', 
                         filename = 'RStata 课程与图表数据库索引',
                         text = '下载 Excel',
                         exportOptions = list(
                           columns = c(0, 1),  # 只导出第1、2列
                           title = 'RStata 课程与图表数据库索引',
                           header = FALSE
                         ))
                  )
                )
  ) -> dt_old

# 复制功能所需的样式与脚本（复制「名称：手机端链接」）
copy_style <- htmltools::tags$style(htmltools::HTML(
  ".dtcopy{margin-left:8px;border:1px solid #3b6fe0;background:#fff;color:#3b6fe0;border-radius:8px;padding:4px 12px;cursor:pointer;font-size:12px;font-weight:600;transition:all .15s ease}
   .dtcopy:hover{background:#3b6fe0;color:#fff;box-shadow:0 3px 10px rgba(59,111,224,.3)}
   .dtcopy.done{border-color:#27b06f;color:#27b06f}
   .dtcopy.done:hover{background:#27b06f;color:#fff}"
))
copy_script <- htmltools::tags$script(htmltools::HTML(
  "function copyText(text, btn){
     function ok(){ if(btn){ btn.classList.add('done'); var t=btn.textContent; btn.textContent='已复制 ✓'; setTimeout(function(){ btn.textContent=t; btn.classList.remove('done'); }, 1200); } }
     function fb(){ var ta=document.createElement('textarea'); ta.value=text; ta.style.position='fixed'; ta.style.top='-9999px'; document.body.appendChild(ta); ta.select(); try{ document.execCommand('copy'); ok(); }catch(e){ alert('复制失败，请手动复制'); } document.body.removeChild(ta); }
     if(navigator.clipboard && navigator.clipboard.writeText){ navigator.clipboard.writeText(text).then(ok).catch(fb); } else { fb(); }
   }
   function copyRow(btn){ var tr=btn.closest('tr'); if(!tr) return; var t=tr.cells[0].textContent.trim(); var link=''; var as=tr.getElementsByTagName('a'); for(var i=0;i<as.length;i++){ var h=as[i].getAttribute('href')||''; if(h.indexOf('rstata.duanshu.com/#/course/')!==-1){ link=h; break; } } if(!link && tr.cells[1]) link=tr.cells[1].textContent.trim(); copyText(t+'：'+link, btn); }"
))

# 仅做样式美化（不改变任何功能），与 index.html 的 navy 主题保持一致
beautify_style <- htmltools::tags$style(htmltools::HTML(
  "/* ===== RStata 课程索引：仅样式美化，不改变任何功能 ===== */
   body{background:linear-gradient(135deg,#f4f7fc 0%,#eaeff8 100%) !important;font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei','Source Han Sans SC',sans-serif !important}
   #htmlwidget_container{max-width:1180px;margin:0 auto !important;padding:34px 20px 56px !important}
   .dataTables_wrapper{background:#fff;border:1px solid #e6ecf7;border-radius:16px;box-shadow:0 10px 34px rgba(21,35,63,.10);padding:20px 20px 16px}
   .dataTables_wrapper caption,table.dataTable caption{caption-side:top !important;text-align:center !important;font-size:26px !important;font-weight:700 !important;color:#1f3a8a !important;letter-spacing:.5px;padding:4px 0 18px !important}
   table.dataTable thead th{background:#f2f6fd !important;color:#1f3a8a !important;font-weight:600;border-bottom:2px solid #d7e0f3 !important;padding:12px 14px !important;white-space:nowrap}
   table.dataTable tbody td{padding:11px 14px !important;color:#36405a;border-top:1px solid #eef1f7 !important}
   table.dataTable tbody tr:nth-child(even) td{background:#fafbfe}
   table.dataTable tbody tr:hover td{background:#eef3ff !important}
   table.dataTable tbody a{color:#3b6fe0;text-decoration:none}
   table.dataTable tbody a:hover{text-decoration:underline}
   .dataTables_wrapper .dataTables_filter input,.dataTables_wrapper tfoot input,.dataTables_wrapper .form-control{border:1px solid #d7e0f3 !important;border-radius:9px !important;padding:6px 11px !important;outline:none;box-shadow:none !important}
   .dataTables_wrapper input:focus{border-color:#3b6fe0 !important;box-shadow:0 0 0 3px rgba(59,111,224,.15) !important}
   .dataTables_wrapper tfoot th{background:#fbfcfe}
   .dt-buttons .dt-button{background:linear-gradient(180deg,#4a7df0,#3b6fe0) !important;color:#fff !important;border:none !important;border-radius:10px !important;padding:8px 16px !important;font-size:13px !important;font-weight:600 !important;box-shadow:0 4px 12px rgba(59,111,224,.28) !important;margin:0 8px 8px 0 !important;transition:transform .12s ease,box-shadow .12s ease}
   .dt-buttons .dt-button:hover{transform:translateY(-1px);box-shadow:0 7px 18px rgba(59,111,224,.38) !important}
   .dataTables_wrapper .dataTables_length select,.dataTables_wrapper .dataTables_length,.dataTables_wrapper .dataTables_info,.dataTables_wrapper .dataTables_filter label{color:#56627a !important;font-size:13px}
   .dataTables_paginate .paginate_button{border:1px solid #e1e8f5 !important;border-radius:8px !important;color:#3b6fe0 !important;background:#fff !important;margin-left:4px !important}
   .dataTables_paginate .paginate_button:hover{background:#eef3ff !important;border-color:#3b6fe0 !important}
   .dataTables_paginate .paginate_button.current,.dataTables_paginate .paginate_button.current:hover{background:#3b6fe0 !important;color:#fff !important;border-color:#3b6fe0 !important}
   /* 嵌入博客文章（iframe 内）时去掉独立页面的留白与悬浮卡片感，做到无缝融合 */
   .in-iframe body{background:#fff !important}
   .in-iframe #htmlwidget_container{max-width:100% !important;margin:0 !important;padding:0 !important}
   .in-iframe .dataTables_wrapper{box-shadow:none !important;border-radius:12px !important}"
))

# 嵌入博客（iframe）时：自动撑高，消除滚动条与“盒子感”
embed_script <- htmltools::tags$script(htmltools::HTML(
  "(function(){
    function sendHeight(){
      try{
        var d=document.documentElement;
        var h=Math.ceil(Math.max(d.scrollHeight,d.offsetHeight,document.body.scrollHeight||0));
        if(window.self!==window.top){ window.parent.postMessage({__rsdbResize:true,height:h},'*'); }
      }catch(e){}
    }
    if('ResizeObserver' in window){ try{ var ro=new ResizeObserver(sendHeight); ro.observe(document.documentElement); }catch(e){} }
    window.addEventListener('resize',sendHeight);
    window.addEventListener('load',sendHeight);
    document.addEventListener('draw.dt',function(){ setTimeout(sendHeight,30); });
    document.addEventListener('init.dt',function(){ setTimeout(sendHeight,30); });
    [200,600,1200,2000].forEach(function(t){ setTimeout(sendHeight,t); });
  })();"
))

# 批量选择与复制（复刻 index.html 交互：勾选 + 全选本页/筛选结果 + 复制选中）
batch_style <- htmltools::tags$style(htmltools::HTML(
  ".dataTables_wrapper .selbar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:#fff;border:1px solid #e6ecf7;border-radius:12px;padding:10px 14px;margin:0 0 14px}
   .dataTables_wrapper .selbar .info{color:#56627a;font-size:13px}
   .dataTables_wrapper .selbar .info b{color:#3b6fe0}
   .dataTables_wrapper .btn-sel{border:1px solid #d7e0f3;background:#fff;color:#36405a;padding:7px 14px;border-radius:9px;cursor:pointer;font-size:13px;font-weight:600;transition:.15s}
   .dataTables_wrapper .btn-sel:hover{border-color:#3b6fe0;color:#3b6fe0}
   .dataTables_wrapper .btn-sel.primary{background:linear-gradient(180deg,#4a7df0,#3b6fe0);color:#fff;border:none}
   .dataTables_wrapper .btn-sel.primary:hover{filter:brightness(1.05)}
   .dataTables_wrapper .btn-sel:disabled{opacity:.5;cursor:not-allowed}
   .dataTables_wrapper .chk{width:16px;height:16px;cursor:pointer;accent-color:#3b6fe0;vertical-align:middle}
   table.dataTable tbody tr.selected td{background:#eef3ff !important}"
))

batch_script <- htmltools::tags$script(htmltools::HTML(
  "(function(){
    var selMap={};
    function J(){ return window.jQuery||window.$; }
    function tableEl(){ return document.querySelector('.dataTables_wrapper table.dataTable'); }
    function api(){ var t=tableEl(), j=J(); return (t&&j)? j(t).DataTable() : null; }
    function rowKey(tr){ var as=tr.getElementsByTagName('a'); for(var i=0;i<as.length;i++){ var h=as[i].getAttribute('href')||''; if(h.indexOf('rstata.duanshu.com/#/course/')!==-1) return h; } return tr.cells[0]?tr.cells[0].textContent.trim():''; }
    function rowHandler(tr){ return function(){ var key=rowKey(tr); if(this.checked){ selMap[key]={t:tr.cells[0].textContent.trim(), l:key}; } else { delete selMap[key]; } tr.classList.toggle('selected', this.checked); syncSelUI(); }; }
    function ensureSelbar(){
      var w=document.querySelector('.dataTables_wrapper'); if(!w||document.getElementById('selbar')) return;
      var bar=document.createElement('div'); bar.className='selbar'; bar.id='selbar';
      bar.innerHTML='<span class=\"info\" id=\"selInfo\">已选 <b>0</b> 项</span><button class=\"btn-sel\" id=\"selectAllFiltered\">全选筛选结果</button><button class=\"btn-sel primary\" id=\"copySelected\" disabled>复制选中</button><button class=\"btn-sel\" id=\"clearSel\">清除</button>';
      w.insertBefore(bar, w.firstChild);
      document.getElementById('selectAllFiltered').addEventListener('click', function(){ var a=api(); if(!a) return; a.rows({search:'applied'}).every(function(){ var d=this.data(); selMap[d[1]]={t:d[0], l:d[1]}; }); syncSelUI(); ensureChecks(); });
      document.getElementById('copySelected').addEventListener('click', function(){ var keys=Object.keys(selMap); if(!keys.length) return; var text=keys.map(function(k){ return selMap[k].t+'：'+selMap[k].l; }).join('\\n'); copyText(text, this); });
      document.getElementById('clearSel').addEventListener('click', function(){ selMap={}; syncSelUI(); ensureChecks(); });
    }
    function ensureChecks(){
      var t=tableEl(); if(!t) return;
      var th0=t.querySelector('thead th:first-child');
      if(th0 && !th0.querySelector('#selectAllPage')){
        th0.innerHTML='<input type=\"checkbox\" class=\"chk\" id=\"selectAllPage\" title=\"全选本页\">';
        document.getElementById('selectAllPage').addEventListener('change', function(){ var a=api(); if(!a) return; var on=this.checked; a.rows({page:'current', search:'applied'}).every(function(){ var d=this.data(); if(on){ selMap[d[1]]={t:d[0], l:d[1]}; } else { delete selMap[d[1]]; } }); syncSelUI(); ensureChecks(); });
      }
      var rows=Array.prototype.slice.call(t.querySelectorAll('tbody tr'));
      rows.forEach(function(tr){ var td0=tr.querySelector('td:first-child'); if(!td0) return; var k=rowKey(tr); var cb=td0.querySelector('.rowchk'); if(!cb){ cb=document.createElement('input'); cb.type='checkbox'; cb.className='rowchk'; cb.style.marginRight='6px'; cb.addEventListener('change', rowHandler(tr)); td0.insertBefore(cb, td0.firstChild); } cb.checked=!!selMap[k]; tr.classList.toggle('selected', cb.checked); });
      syncHeader();
    }
    function syncHeader(){
      var sap=document.getElementById('selectAllPage'); if(!sap) return;
      var t=tableEl(); if(!t) return;
      var rows=Array.prototype.slice.call(t.querySelectorAll('tbody tr'));
      var keys=rows.map(rowKey);
      var onPage=keys.length>0 && keys.every(function(k){ return !!selMap[k]; });
      var some=keys.some(function(k){ return !!selMap[k]; });
      sap.checked=onPage; sap.indeterminate=(!onPage && some);
    }
    function syncSelUI(){ var n=Object.keys(selMap).length; var info=document.getElementById('selInfo'); if(info) info.innerHTML='已选 <b>'+n+'</b> 项'; var cs=document.getElementById('copySelected'); if(cs) cs.disabled=(n===0); syncHeader(); }
    function init(){ ensureSelbar(); ensureChecks(); }
    document.addEventListener('init.dt', init);
    document.addEventListener('draw.dt', function(){ ensureChecks(); });
    document.addEventListener('length.dt', function(){ ensureChecks(); });
    [200,500,1000,2000].forEach(function(t){ setTimeout(init, t); });
  })();"
))

# 三层递进检索（仅检索名称列）：复刻 index.html 的交互到 DT 版
stage_style <- htmltools::tags$style(htmltools::HTML(
  ".dataTables_wrapper .dataTables_filter{display:none!important}
   .dataTables_wrapper .searchbar{display:flex;align-items:center;gap:8px;flex-wrap:wrap;background:#fff;border:1px solid #e6ecf7;border-radius:12px;padding:10px 14px;margin:0 0 14px}
   .dataTables_wrapper .searchbar .stage-info{color:#56627a;font-size:12px;margin-right:2px}
   .dataTables_wrapper .searchbar .search{position:relative}
   .dataTables_wrapper .searchbar input{border:1px solid #d7e0f3;border-radius:9px;padding:6px 26px 6px 10px;width:190px;font-size:13px;outline:none;background:#fbfcfe}
   .dataTables_wrapper .searchbar input:focus{border-color:#3b6fe0;box-shadow:0 0 0 3px rgba(59,111,224,.15)}
   .dataTables_wrapper .searchbar .clear{position:absolute;right:5px;top:50%;transform:translateY(-50%);border:none;background:transparent;color:#56627a;cursor:pointer;font-size:15px;line-height:1;padding:2px 5px;border-radius:6px;display:none}
   .dataTables_wrapper .searchbar .search.has-value .clear{display:block}
   .dataTables_wrapper .searchbar .clear:hover{background:#eef3ff;color:#3b6fe0}
   .dataTables_wrapper .searchbar .hide-old{display:inline-flex;align-items:center;gap:6px;color:#56627a;font-size:13px;white-space:nowrap;cursor:pointer;user-select:none}
   .dataTables_wrapper .searchbar .hide-old:hover{color:#3b6fe0}
   @media(max-width:760px){.dataTables_wrapper .searchbar input{width:100%}.dataTables_wrapper .searchbar .search{flex:1 1 100%}}"
))

stage_script <- htmltools::tags$script(htmltools::HTML(
  "(function(){
    var qs=['','',''];
    var searchFilterInstalled=false;
    var table=null;
    function J(){ return window.jQuery||window.$; }
    function getTable(){
      if(table) return table;
      var t=document.querySelector('.dataTables_wrapper table.dataTable'), j=J();
      if(t&&j&&j.fn.dataTable&&j.fn.dataTable.isDataTable(t)) table=j(t).DataTable();
      return table;
    }
    function installFilter(){
      var j=J(); if(!j||!j.fn.dataTable||searchFilterInstalled) return;
      j.fn.dataTable.ext.search.push(function(settings, data, dataIndex){
        var cb=document.getElementById('hideOldChecked');
        if(cb && cb.checked && /旧版本|不建议/.test(String(data[0]==null?'':data[0]))) return false;
        for(var i=0;i<qs.length;i++){
          var q=qs[i].trim().toLowerCase();
          if(q && String(data[0]==null?'':data[0]).toLowerCase().indexOf(q)===-1) return false;
        }
        return true;
      });
      searchFilterInstalled=true;
    }
    function ensureSearchbar(){
      var w=document.querySelector('.dataTables_wrapper'); if(!w||document.getElementById('oldSearchbar')) return;
      var bar=document.createElement('div'); bar.className='searchbar'; bar.id='oldSearchbar';
      bar.innerHTML=\"<span class='stage-info' id='stageInfo'></span>\"+
        \"<label class='hide-old' title='勾选后隐藏名称含「旧版本」或「不建议」的条目'><input type='checkbox' id='hideOldChecked' checked /> 去除旧版本</label>\"+
        \"<div class='search' data-stage='1'><input id='oldSearch1' placeholder='① 第一层：搜索名称…' /><button type='button' class='clear' title='清空本层检索'>×</button></div>\"+
        \"<div class='search' data-stage='2'><input id='oldSearch2' placeholder='② 在第一层结果中再检索…' /><button type='button' class='clear' title='清空本层检索'>×</button></div>\"+
        \"<div class='search' data-stage='3'><input id='oldSearch3' placeholder='③ 在前两层结果中再检索…' /><button type='button' class='clear' title='清空本层检索'>×</button></div>\";
      w.insertBefore(bar, document.getElementById('selbar')||w.firstChild);
      ['oldSearch1','oldSearch2','oldSearch3'].forEach(function(id,i){
        var input=document.getElementById(id), wrap=input.parentNode, clear=wrap.querySelector('.clear');
        function update(){ qs[i]=input.value; wrap.classList.toggle('has-value', !!input.value); var dt=getTable(); if(dt) dt.draw(); else updateCounts(); }
        input.addEventListener('input', update);
        input.addEventListener('keydown', function(e){ if(e.key==='Escape'){ input.value=''; update(); } });
        clear.addEventListener('click', function(){ input.value=''; update(); input.focus(); });
      });
      var cb=document.getElementById('hideOldChecked');
      if(cb) cb.addEventListener('change', function(){ var dt=getTable(); if(dt) dt.draw(); else updateCounts(); });
      installFilter();
      setTimeout(updateCounts, 50);
    }
    function updateCounts(){
      var dt=getTable(), info=document.getElementById('stageInfo'); if(!dt||!info) return;
      var cb=document.getElementById('hideOldChecked');
      var data=dt.rows().data().toArray(), stages=[cb && cb.checked ? data.filter(function(r){ return !/旧版本|不建议/.test(String(r[0]==null?'':r[0])); }) : data];
      qs.forEach(function(q){ q=q.trim().toLowerCase(); var prev=stages[stages.length-1]; stages.push(q? prev.filter(function(r){ return String(r[0]==null?'':r[0]).toLowerCase().indexOf(q)!==-1; }) : prev); });
      var marks=['①','②','③'], parts=[];
      for(var i=0;i<3;i++){ if(qs[i].trim()) parts.push(marks[i]+' '+stages[i+1].length); }
      info.textContent=parts.length?parts.join(' → ')+'；':'';
    }
    function init(){ ensureSearchbar(); installFilter(); updateCounts(); }
    document.addEventListener('init.dt', init);
    document.addEventListener('draw.dt', function(){ setTimeout(updateCounts, 10); });
    [200,500,1000,2000].forEach(function(t){ setTimeout(init, t); });
  })();"
))

dt_old %>% 
  htmlwidgets::appendContent(copy_style, copy_script, beautify_style, embed_script, batch_style, batch_script, stage_style, stage_script) %>% 
  htmlwidgets::saveWidget("index-old.html", title = "RStata 课程与图表数据库索引") 

# 读取原始 HTML 文件
html_content <- readLines("index-old.html")

# 在 </head> 前插入 favicon
modified_content <- sub(
  "</head>",
  paste0('<link rel="icon" href="', favicon_data_uri, '">\n</head>'),
  html_content
)
# 若是嵌入博客（iframe）内打开，则给 <html> 加 in-iframe 类，便于无缝样式接管
modified_content <- sub(
  '<body style="background-color: white;">',
  '<body style="background-color: white;">\n<script>if(window.self!==window.top){document.documentElement.className+=\' in-iframe\';}</script>',
  modified_content
)

# 保存修改后的文件
writeLines(modified_content, "index-old.html")

# ============ 生成功能更丰富、页面更精美的 index.html ============
# 采用自包含单页（数据内嵌为 JSON，离线可用），不再依赖 DT / CDN
library(jsonlite)

# 准备展示数据：保留「类别」用于筛选，并生成 PC 端链接
df_show <- df %>% 
  mutate(标题 = str_remove_all(标题, "名师讲堂｜"),
         标题 = str_replace_all(标题, "~", "～")) %>% 
  mutate(PC端链接 = str_replace_all(链接, 
          "https://rstata.duanshu.com/#/course/", 
          "https://rstata-pc.duanshu.com/course/detail/")) %>% 
  select(标题, 链接, 类别, PC端链接)

# 转为 JSON 内嵌到 HTML
data_json <- jsonlite::toJSON(
  df_show, auto_unbox = TRUE, dataframe = "rows", na = "null"
)

# ---- HTML 模板（数据占位符为 ___DATA___）----
html_template <- '<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>RStata 课程与图表数据库索引</title>
<link rel="icon" href="___FAVICON___" />
<style>
:root{
  --navy:#15233f; --navy2:#21365c; --accent:#3b6fe0;
  --bg:#eef1f6; --card:#ffffff; --text:#1f2733; --muted:#6b7686; --line:#e3e8f0;
  --c-course:#3b6fe0; --c-lecture:#e0a52e; --c-data:#27b06f;
  --shadow:0 6px 22px rgba(21,35,63,.10);
}
*{box-sizing:border-box}
html,body{margin:0;padding:0}
body{font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Source Han Sans SC","Noto Sans CJK SC",sans-serif;background:var(--bg);color:var(--text);line-height:1.6}
header.hero{background:linear-gradient(135deg,var(--navy) 0%,var(--navy2) 100%);color:#fff;padding:38px 24px 30px}
.hero-inner{max-width:1180px;margin:0 auto;display:flex;align-items:center;gap:18px;flex-wrap:wrap}
.hero img.logo{width:54px;height:54px;border-radius:14px;background:#fff;padding:6px;box-shadow:var(--shadow)}
.hero h1{margin:0;font-size:26px;font-weight:700;letter-spacing:.5px}
.hero p{margin:4px 0 0;color:#c4d0e6;font-size:14px}
main{max-width:1180px;margin:-22px auto 40px;padding:0 24px}
.stats{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:22px}
.stat{background:var(--card);border-radius:16px;padding:18px 20px;box-shadow:var(--shadow);border:1px solid var(--line)}
.stat .num{font-size:30px;font-weight:800;line-height:1}
.stat .lbl{margin-top:6px;color:var(--muted);font-size:13px}
.stat.total .num{color:var(--accent)} .stat.c1 .num{color:var(--c-course)}
.stat.c2 .num{color:var(--c-lecture)} .stat.c3 .num{color:var(--c-data)}
.toolbar{display:flex;justify-content:space-between;align-items:center;gap:14px;flex-wrap:wrap;background:var(--card);border:1px solid var(--line);border-radius:14px;padding:14px 16px;box-shadow:var(--shadow)}
.tabs{display:flex;gap:8px;flex-wrap:wrap}
.tab{border:1px solid var(--line);background:#fff;color:var(--text);padding:8px 16px;border-radius:999px;cursor:pointer;font-size:14px;transition:.18s;font-weight:600}
.tab:hover{border-color:var(--accent)}
.tab.active{background:var(--accent);border-color:var(--accent);color:#fff}
.controls{display:flex;gap:10px;align-items:center;flex-wrap:wrap}
.search-group{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.search{position:relative}
.search input{border:1px solid var(--line);border-radius:10px;padding:9px 30px 9px 34px;width:196px;font-size:13px;outline:none;transition:.18s;background:#fbfcfe}
.search input:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(59,111,224,.15)}
.search svg{position:absolute;left:11px;top:50%;transform:translateY(-50%);opacity:.5}
.search .clear{position:absolute;right:7px;top:50%;transform:translateY(-50%);border:none;background:transparent;color:var(--muted);cursor:pointer;font-size:16px;line-height:1;padding:2px 5px;border-radius:6px;display:none}
.search.has-value .clear{display:block}
.search .clear:hover{background:#eef3ff;color:var(--accent)}
.viewtoggle{display:flex;border:1px solid var(--line);border-radius:10px;overflow:hidden}
.viewtoggle button{border:none;background:#fff;padding:9px 14px;cursor:pointer;font-size:13px;color:var(--muted)}
.viewtoggle button.active{background:var(--accent);color:#fff}
.btn-dl{border:1px solid var(--accent);background:#fff;color:var(--accent);padding:9px 16px;border-radius:10px;cursor:pointer;font-size:13px;font-weight:600;transition:.18s}
.btn-dl:hover{background:var(--accent);color:#fff}
.resultcount{color:var(--muted);font-size:13px;margin:14px 2px 10px}
.table-wrap{background:var(--card);border:1px solid var(--line);border-radius:14px;box-shadow:var(--shadow);overflow:hidden}
table{width:100%;border-collapse:collapse;font-size:14px}
thead th{background:#f5f7fb;text-align:left;padding:13px 16px;font-weight:700;color:var(--muted);border-bottom:1px solid var(--line);position:sticky;top:0}
tbody td{padding:13px 16px;border-bottom:1px solid var(--line);vertical-align:middle}
tbody tr:hover{background:#f7f9fd}
.badge{display:inline-block;padding:3px 11px;border-radius:999px;font-size:12px;font-weight:700;color:#fff}
.badge.课程{background:var(--c-course)} .badge.名师讲堂{background:var(--c-lecture)} .badge.数据资料{background:var(--c-data)}
.title-cell{font-weight:600;max-width:560px}
.links a{display:inline-block;margin-right:8px;padding:6px 13px;border-radius:9px;font-size:13px;text-decoration:none;font-weight:600}
.links a.m{background:rgba(59,111,224,.1);color:var(--accent)} .links a.p{background:rgba(39,176,111,.12);color:var(--c-data)}
.links a:hover{filter:brightness(.96);text-decoration:underline}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px}
.card{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:18px;box-shadow:var(--shadow);display:flex;flex-direction:column;gap:12px;transition:.18s}
.card:hover{transform:translateY(-3px);box-shadow:0 12px 28px rgba(21,35,63,.16)}
.card .top{display:flex;justify-content:space-between;align-items:center}
.card .ctitle{font-weight:700;font-size:15px;line-height:1.5}
.card .cactions{display:flex;gap:8px;margin-top:auto}
.card .cactions a{flex:1;text-align:center;padding:9px 0;border-radius:10px;font-size:13px;text-decoration:none;font-weight:600}
.card .cactions a.m{background:rgba(59,111,224,.1);color:var(--accent)} .card .cactions a.p{background:rgba(39,176,111,.12);color:var(--c-data)}
.card .copy{border:1px solid var(--line);background:#fff;color:var(--muted);border-radius:10px;padding:9px 0;cursor:pointer;font-size:13px;flex:1}
.empty{text-align:center;color:var(--muted);padding:50px 0}
.pager{display:flex;justify-content:center;align-items:center;gap:10px;margin:20px 0 8px;flex-wrap:wrap}
.pager .pg{border:1px solid var(--line);background:#fff;color:var(--text);padding:8px 14px;border-radius:10px;cursor:pointer;font-size:13px;font-weight:600;transition:.18s}
.pager .pg:hover:not([disabled]){border-color:var(--accent);color:var(--accent)}
.pager .pg[disabled]{opacity:.45;cursor:not-allowed}
.pager .pginfo{color:var(--muted);font-size:13px;margin:0 4px}
.pager .pginfo b{color:var(--text)}
.pgsize{display:flex;align-items:center;gap:6px;color:var(--muted);font-size:13px}
.pgsize select{border:1px solid var(--line);border-radius:10px;padding:8px 10px;font-size:13px;outline:none;background:#fbfcfe;cursor:pointer;transition:.18s}
.pgsize select:focus{border-color:var(--accent)}
.chk{width:16px;height:16px;cursor:pointer;accent-color:var(--accent);vertical-align:middle}
.filter-old{display:inline-flex;align-items:center;gap:6px;color:var(--muted);font-size:13px;white-space:nowrap;cursor:pointer;user-select:none}
.filter-old:hover{color:var(--accent)}
tr.selected{background:#eef3ff}
.card.selected{border-color:var(--accent);box-shadow:0 0 0 2px rgba(59,111,224,.22)}
.copy-btn{border:1px solid var(--line);background:#fff;color:var(--muted);border-radius:9px;padding:6px 12px;cursor:pointer;font-size:13px;font-weight:600;transition:.18s;white-space:nowrap}
.copy-btn:hover{border-color:var(--accent);color:var(--accent)}
.copy-btn.done{border-color:var(--c-data);color:var(--c-data)}
.selbar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:var(--card);border:1px solid var(--line);border-radius:14px;padding:12px 16px;box-shadow:var(--shadow);margin:14px 0}
.selbar .info{color:var(--muted);font-size:13px}
.selbar .info b{color:var(--accent)}
.btn-sel{border:1px solid var(--accent);background:#fff;color:var(--accent);padding:8px 14px;border-radius:10px;cursor:pointer;font-size:13px;font-weight:600;transition:.18s}
.btn-sel:hover{background:var(--accent);color:#fff}
.btn-sel.primary{background:var(--accent);color:#fff}
.btn-sel[disabled]{opacity:.5;cursor:not-allowed}
footer{max-width:1180px;margin:0 auto;padding:24px;text-align:center;color:var(--muted);font-size:13px}
@media(max-width:760px){
  .stats{grid-template-columns:repeat(2,1fr)}
  .search-group{width:100%} .search{flex:1 1 100%} .search input{width:100%} .hero h1{font-size:21px}
}
</style>
</head>
<body>
<header class="hero">
  <div class="hero-inner">
    <img class="logo" src="https://tidyfriday.cn/images/pad.svg" alt="RStata" />
    <div>
      <h1>RStata 课程与图表数据库索引</h1>
      <p>一站式检索 RStata 数据中心全部课程、名师讲堂与数据资料</p>
    </div>
  </div>
</header>
<main>
  <section class="stats" id="stats"></section>
  <section class="toolbar">
    <div class="tabs" id="tabs"></div>
    <div class="controls">
      <div class="search-group" id="searchGroup">
        <div class="search" data-stage="1">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6b7686" stroke-width="2"><circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input id="search1" placeholder="① 第一层：搜索名称…" />
          <button type="button" class="clear" title="清空本层检索">×</button>
        </div>
        <div class="search" data-stage="2">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6b7686" stroke-width="2"><circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input id="search2" placeholder="② 在第一层结果中再检索…" />
          <button type="button" class="clear" title="清空本层检索">×</button>
        </div>
        <div class="search" data-stage="3">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6b7686" stroke-width="2"><circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input id="search3" placeholder="③ 在前两层结果中再检索…" />
          <button type="button" class="clear" title="清空本层检索">×</button>
        </div>
      </div>
      <label class="filter-old" title="勾选后隐藏名称含「旧版本」或「不建议」的条目"><input type="checkbox" class="chk" id="hideOld" checked />去除旧版本</label>
      <label class="pgsize">每页
        <select id="pageSize">
          <option value="10">10</option>
          <option value="20" selected>20</option>
          <option value="50">50</option>
          <option value="100">100</option>
          <option value="all">全部</option>
        </select>
      </label>
      <div class="viewtoggle">
        <button data-view="table" class="active">表格</button>
        <button data-view="card">卡片</button>
      </div>
      <button class="btn-dl" id="download">下载 CSV</button>
    </div>
  </section>
  <div class="selbar" id="selbar">
    <span class="info">已选 <b id="selCount">0</b> 项</span>
    <button class="btn-sel" id="selectAllFiltered">全选筛选结果</button>
    <button class="btn-sel primary" id="copySelected">复制选中</button>
    <button class="btn-sel" id="clearSel">清空选择</button>
  </div>
  <div class="resultcount" id="resultcount"></div>
  <div class="table-wrap" id="tableView">
    <table>
      <thead><tr><th style="width:42px"><input type="checkbox" class="chk" id="selectAllPage" title="全选本页" /></th><th>类别</th><th>名称</th><th>访问</th><th style="width:92px">复制</th></tr></thead>
      <tbody id="tbody"></tbody>
    </table>
    <div id="emptyRow" class="empty" style="display:none">没有匹配的资源</div>
  </div>
  <div class="cards" id="cardView"></div>
  <div class="pager" id="pager"></div>
</main>
<footer>RStata 数据中心 · 数据来源：rstata.duanshu.com ｜ 本页由课程列表爬取.R 自动生成</footer>
<script>
const DATA = ___DATA___;

function el(tag, cls, txt){
  var e=document.createElement(tag);
  if(cls) e.setAttribute("class", cls);
  if(txt!=null) e.textContent=txt;
  return e;
}
function makeLink(url, cls, txt){
  var a=el("a", cls, txt);
  a.setAttribute("href", url);
  a.setAttribute("target", "_blank");
  return a;
}
function makeStat(num, lbl, cls){
  var card=el("div", "stat " + cls);
  card.appendChild(el("div", "num", String(num)));
  card.appendChild(el("div", "lbl", lbl));
  return card;
}
function matchQuery(d, q){
  if(!q) return true;
  return String(d["标题"]||"").toLowerCase().includes(q);
}
function isOld(d){
  var t=String(d["标题"]||"");
  return t.indexOf("旧版本")!==-1 || t.indexOf("不建议")!==-1;
}
function filtered(){
  var qs=state.qs.map(function(s){ return String(s==null?"":s).trim().toLowerCase(); });
  var stages=[DATA.filter(function(d){ return (state.cat==="全部" || d["类别"]===state.cat) && !(state.hideOld && isOld(d)); })];
  qs.forEach(function(q){
    var prev=stages[stages.length-1];
    stages.push(prev.filter(function(d){ return matchQuery(d, q); }));
  });
  state.stageCounts=[stages[1].length, stages[2].length, stages[3].length];
  return stages[3];
}
function renderStats(){
  var c={"课程":0,"名师讲堂":0,"数据资料":0};
  DATA.forEach(function(d){ if(c[d["类别"]]!=null) c[d["类别"]]++; });
  var box=document.getElementById("stats"); box.innerHTML="";
  box.appendChild(makeStat(DATA.length, "全部资源", "total"));
  box.appendChild(makeStat(c["课程"], "课程", "c1"));
  box.appendChild(makeStat(c["名师讲堂"], "名师讲堂", "c2"));
  box.appendChild(makeStat(c["数据资料"], "数据资料", "c3"));
}
function renderTabs(){
  var tabs=["全部","课程","名师讲堂","数据资料"];
  var box=document.getElementById("tabs"); box.innerHTML="";
  tabs.forEach(function(t){
    var d=el("div", "tab" + (state.cat===t ? " active" : ""), t);
    d.setAttribute("data-cat", t);
    d.addEventListener("click", function(){ state.cat=t; state.page=1; renderTabs(); renderAll(); });
    box.appendChild(d);
  });
}
function renderTable(rows){
  var tb=document.getElementById("tbody"); tb.innerHTML="";
  var er=document.getElementById("emptyRow");
  if(!rows.length){ er.style.display=""; return; }
  er.style.display="none";
  rows.forEach(function(d){
    var key=d["链接"];
    var tr=el("tr");
    if(state.selected.has(key)) tr.className="selected";
    var td0=el("td");
    var cb=el("input","chk"); cb.type="checkbox"; cb.checked=state.selected.has(key);
    cb.setAttribute("data-key", key);
    cb.addEventListener("change", function(){ toggleSel(key, cb.checked); });
    td0.appendChild(cb); tr.appendChild(td0);
    var td1=el("td"); td1.appendChild(el("span","badge "+d["类别"], d["类别"])); tr.appendChild(td1);
    tr.appendChild(el("td","title-cell", d["标题"]));
    var td3=el("td","links");
    td3.appendChild(makeLink(d["链接"],"m","手机端"));
    td3.appendChild(makeLink(d["PC端链接"],"p","PC端"));
    tr.appendChild(td3);
    var td4=el("td");
    var cp=el("button","copy-btn","复制");
    cp.addEventListener("click", function(){ copyOne(d, cp); });
    td4.appendChild(cp); tr.appendChild(td4);
    tb.appendChild(tr);
  });
  syncSelUI();
}
function renderCards(rows){
  var box=document.getElementById("cardView"); box.innerHTML="";
  if(!rows.length){ box.appendChild(el("div","empty","没有匹配的资源")); return; }
  rows.forEach(function(d){
    var key=d["链接"];
    var card=el("div","card"); if(state.selected.has(key)) card.className="card selected";
    var top=el("div","top"); top.appendChild(el("span","badge "+d["类别"], d["类别"]));
    var cb=el("input","chk"); cb.type="checkbox"; cb.checked=state.selected.has(key); cb.setAttribute("data-key", key);
    cb.addEventListener("change", function(){ toggleSel(key, cb.checked); });
    top.appendChild(cb); card.appendChild(top);
    card.appendChild(el("div","ctitle", d["标题"]));
    var actions=el("div","cactions");
    actions.appendChild(makeLink(d["链接"],"m","手机端打开"));
    actions.appendChild(makeLink(d["PC端链接"],"p","PC端打开"));
    card.appendChild(actions);
    var copy=el("button","copy","复制：链接");
    copy.addEventListener("click", function(){ copyOne(d, copy); });
    card.appendChild(copy);
    box.appendChild(card);
  });
  syncSelUI();
}
function totalPages(total){
  if(state.pageSize==="all") return 1;
  return Math.max(1, Math.ceil(total/state.pageSize));
}
function pageRows(rows){
  if(state.pageSize==="all") return rows;
  var ps=state.pageSize, pages=totalPages(rows.length);
  if(state.page>pages) state.page=pages;
  if(state.page<1) state.page=1;
  var start=(state.page-1)*ps;
  return rows.slice(start, start+ps);
}
function renderPager(total){
  var box=document.getElementById("pager"); box.innerHTML="";
  var pages=totalPages(total);
  if(state.page>pages) state.page=pages;
  if(state.page<1) state.page=1;
  function mk(label, dis, go){
    var b=el("button","pg",label);
    if(dis) b.setAttribute("disabled","");
    else b.addEventListener("click", function(){ state.page=go; renderAll(); });
    return b;
  }
  box.appendChild(mk("« 首页", state.page<=1, 1));
  box.appendChild(mk("‹ 上一页", state.page<=1, state.page-1));
  box.appendChild(el("span","pginfo","第 " + state.page + " / " + pages + " 页"));
  box.appendChild(mk("下一页 ›", state.page>=pages, state.page+1));
  box.appendChild(mk("末页 »", state.page>=pages, pages));
}
function renderAll(){
  var all=filtered();
  var rows=pageRows(all);
  if(state.view==="table"){
    document.getElementById("tableView").style.display="";
    document.getElementById("cardView").style.display="none";
    renderTable(rows);
  } else {
    document.getElementById("tableView").style.display="none";
    document.getElementById("cardView").style.display="";
    renderCards(rows);
  }
  var tp=totalPages(all.length);
  var parts=[];
  if(state.qs[0] && state.qs[0].trim()) parts.push("① " + state.stageCounts[0]);
  if(state.qs[1] && state.qs[1].trim()) parts.push("② " + state.stageCounts[1]);
  if(state.qs[2] && state.qs[2].trim()) parts.push("③ " + state.stageCounts[2]);
  var stageText=parts.length ? parts.join(" → ") + "；" : "";
  document.getElementById("resultcount").textContent=stageText + "共 " + all.length + " 项，第 " + state.page + " / " + tp + " 页，本页显示 " + rows.length + " 条";
  renderPager(all.length);
}
var state={cat:"全部",qs:["","",""],stageCounts:[0,0,0],view:"table",page:1,pageSize:20,selected:new Set(),hideOld:document.getElementById("hideOld").checked};
function copyText(text, btn){
  function ok(){ if(btn){ btn.classList.add("done"); var t=btn.textContent; btn.textContent="已复制 ✓"; setTimeout(function(){ btn.textContent=t; btn.classList.remove("done"); }, 1200); } }
  function fb(){ var ta=document.createElement("textarea"); ta.value=text; ta.style.position="fixed"; ta.style.top="-9999px"; document.body.appendChild(ta); ta.select(); try{ document.execCommand("copy"); ok(); }catch(e){ alert("复制失败，请手动复制"); } document.body.removeChild(ta); }
  if(navigator.clipboard && navigator.clipboard.writeText){ navigator.clipboard.writeText(text).then(ok).catch(fb); } else { fb(); }
}
function copyOne(d, btn){ copyText(d["标题"] + "：" + d["链接"], btn); }
function toggleSel(key, on){ if(on) state.selected.add(key); else state.selected.delete(key); syncSelUI(); }
function syncSelUI(){
  var n=state.selected.size;
  var sc=document.getElementById("selCount"); if(sc) sc.textContent=n;
  var cs=document.getElementById("copySelected"); if(cs) cs.disabled=(n===0);
  var sap=document.getElementById("selectAllPage");
  if(sap){ var pageKeys=pageRows(filtered()).map(function(d){ return d["链接"]; }); var onPage=pageKeys.length>0 && pageKeys.every(function(k){ return state.selected.has(k); }); var some=pageKeys.some(function(k){ return state.selected.has(k); }); sap.checked=onPage; sap.indeterminate=(!onPage && some); }
}
document.getElementById("selectAllPage").addEventListener("change", function(){
  var pageKeys=pageRows(filtered()).map(function(d){ return d["链接"]; });
  if(this.checked){ pageKeys.forEach(function(k){ state.selected.add(k); }); } else { pageKeys.forEach(function(k){ state.selected.delete(k); }); }
  syncSelUI(); renderTable(pageRows(filtered()));
});
document.getElementById("selectAllFiltered").addEventListener("click", function(){
  filtered().forEach(function(d){ state.selected.add(d["链接"]); }); syncSelUI(); renderAll();
});
document.getElementById("copySelected").addEventListener("click", function(){
  var items=DATA.filter(function(d){ return state.selected.has(d["链接"]); });
  if(!items.length) return;
  var text=items.map(function(d){ return d["标题"] + "：" + d["链接"]; }).join(String.fromCharCode(10));
  copyText(text, this);
});
document.getElementById("clearSel").addEventListener("click", function(){ state.selected.clear(); syncSelUI(); renderAll(); });
document.getElementById("hideOld").addEventListener("change", function(){
  state.hideOld=this.checked; state.page=1;
  var keys=new Set(filtered().map(function(d){ return d["链接"]; }));
  state.selected.forEach(function(k){ if(!keys.has(k)) state.selected.delete(k); });
  renderAll();
});
["search1","search2","search3"].forEach(function(id, i){
  var input=document.getElementById(id);
  var wrap=input.parentNode;
  var clear=wrap.querySelector(".clear");
  function apply(){ state.qs[i]=input.value; wrap.classList.toggle("has-value", !!input.value); state.page=1; renderAll(); }
  input.addEventListener("input", apply);
  input.addEventListener("keydown", function(e){ if(e.key==="Escape"){ input.value=""; apply(); } });
  clear.addEventListener("click", function(){ input.value=""; apply(); input.focus(); });
});
document.querySelectorAll(".viewtoggle button").forEach(function(b){ b.onclick=function(){
  state.view=b.dataset.view;
  state.page=1;
  document.querySelectorAll(".viewtoggle button").forEach(function(x){ x.classList.remove("active"); });
  b.classList.add("active"); renderAll();
}; });
document.getElementById("pageSize").addEventListener("change", function(e){
  var v=e.target.value; state.pageSize=(v==="all"?"all":parseInt(v,10)); state.page=1; renderAll();
});
document.getElementById("download").addEventListener("click", function(){
  var rows=filtered();
  var q=String.fromCharCode(34), nl=String.fromCharCode(10);
  var head=["标题","链接","类别","PC端链接"];
  var out=[head.join(",")];
  rows.forEach(function(d){
    out.push([d["标题"],d["链接"],d["类别"],d["PC端链接"]].map(function(v){
      return q + String(v==null?"":v).replace(new RegExp(q,"g"), q+q) + q;
    }).join(","));
  });
  var csv=out.join(nl);
  var blob=new Blob(["﻿"+csv], {type:"text/csv;charset=utf-8"});
  var a=document.createElement("a"); a.href=URL.createObjectURL(blob);
  a.download="RStata_课程与图表数据库索引.csv"; a.click();
});
renderStats(); renderTabs(); renderAll();
</script>
</body>
</html>'

# 注入数据并写出 index.html
html_out <- gsub("___DATA___", data_json, html_template, fixed = TRUE)
html_out <- gsub("___FAVICON___", favicon_data_uri, html_out, fixed = TRUE)
writeLines(html_out, "index.html")

# read_csv("RStata 课程与图表数据库索引.csv") %>% 
#   transmute(text = paste0("[", 标题, "](", 链接, ")")) %>% 
#   write_csv("RStata 课程&数据列表.csv")

lst$response$data %>% 
  transpose() %>% 
  as_tibble() %>% 
  select(title, hashid, price, create_time, subscribe) %>% 
  unnest() %>% 
  mutate(create_time = lubridate::ymd_hms(create_time)) %>% 
  filter(create_time >= ymd("2025-01-01")) %>% 
  arrange(desc(subscribe)) %>% 
  mutate(class = case_when(
    price == "1000.00" ~ "数据资料",
    price == "999.00" ~ "课程",
    price == "1800.00" ~ "名师讲堂",
    price == "2800.00" ~ "名师讲堂",
    price == "0.00" ~ "数据资料",
    price == "1199.00" ~ "课程",
    price == "2880.00" ~ "名师讲堂",
    price == "3060.00" ~ "名师讲堂",
    price == "2400.00" ~ "名师讲堂",
    T ~ "课程"
  )) %>% 
  select(-price) %>% 
  mutate(title = str_remove_all(title, "旧版本｜")) %>% 
  select(-subscribe) -> dfb 

# 系列课程订阅排行榜
dfb %>% 
  filter(class == "数据资料") %>% 
  select(title, create_time) %>% 
  set_names("课程名称", "创建时间") %>% 
  mutate(排名 = row_number()) %>% 
  select(排名, everything()) %>% 
  slice(1:100) %>% 
  kableExtra::kable()
  
dfb %>% 
  filter(class == "数据资料")

dfb %>% 
  write_csv("classdata.csv")

df %>% 
  select(标题) %>% 
  write_csv("可以年度更新的课程和数据.csv") 

df

file.copy("~/Documents/GitHub/tfsite/themes/navy/source/searchtable/RStata 课程&数据列表raw.csv", "~/Documents/global_dir/data.csv", overwrite = T)
