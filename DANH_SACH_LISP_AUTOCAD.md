# ⚡ BẢNG TRA CỨU LISP AUTOCAD & PHÍM TẮT TIỆN ÍCH

> 💡 **Mẹo:** Bạn có thể mở trực tiếp ứng dụng tra cứu trực quan tại: [`TRA_CUU_LISP_AUTOCAD.html`](TRA_CUU_LISP_AUTOCAD.html) *(có ô tìm kiếm trực tiếp và nút 1-click copy lệnh)* hoặc mở bằng Excel tại [`TRA_CUU_LISP_AUTOCAD.csv`](TRA_CUU_LISP_AUTOCAD.csv).

---

## ⭐ TÂM ĐIỂM: LISP `CBO` - CHANGE BLOCK ORIGIN (GIỮ NGUYÊN VỊ TRÍ)

* **Tập tin:** [`CBO_Change_Block_Origin.lsp`](Favorite/CBO_Change_Block_Origin.lsp)
* **Lệnh gọi:** `CBO`
* **Công dụng:** Thay đổi tọa độ điểm gốc (Origin) của Block nhưng **100% các đối tượng trên bản vẽ giữ nguyên vị trí hình học** (hỗ trợ cả Dynamic Block không bị nhảy, tự động `ATTSYNC` và mở khóa layer tạm thời).

---

## 📌 MỤC LỤC NHANH THEO NHÓM CHỨC NĂNG

- [Block (12 lisp)](#block)
- [Dimension & Leader (11 lisp)](#dimension--leader)
- [Text & Font (20 lisp)](#text--font)
- [Hatch (Mặt cắt) (7 lisp)](#hatch-mặt-cắt)
- [Polyline & Hình học (16 lisp)](#polyline--hình-học)
- [Layer & Hiển thị (7 lisp)](#layer--hiển-thị)
- [In ấn tự động (3 lisp)](#in-ấn-tự-động)
- [Trắc địa & Tọa độ (2 lisp)](#trắc-địa--tọa-độ)
- [Kiến trúc - Kết cấu (3 lisp)](#kiến-trúc---kết-cấu)
- [Đánh số tự động (1 lisp)](#đánh-số-tự-động)
- [Dọn dẹp & Tối ưu (3 lisp)](#dọn-dẹp--tối-ưu)
- [Hình học 2D/3D (1 lisp)](#hình-học-2d-3d)
- [Tiện ích vẽ nhanh (3 lisp)](#tiện-ích-vẽ-nhanh)
- [Tiện ích khác (34 lisp)](#tiện-ích-khác)

---

### <a id="block"></a>📁 Block (12 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `ATB` | [ATB_AddObjectsToBlockV1-2.lsp](ATB_AddObjectsToBlockV1-2.lsp) | Thêm nhanh các đối tượng bên ngoài vào bên trong định nghĩa Block có sẵn. |
| 2 | `CBA` | [CBA_CountBlocksByAttribValue.lsp](CBA_CountBlocksByAttribValue.lsp) | Tiện ích quản lý và xử lý Block. |
| 3 | `CBO` | [CBO_Change_Block_Origin.lsp](Favorite/CBO_Change_Block_Origin.lsp) | Thay đổi điểm gốc (Origin) của Block nhưng GIỮ NGUYÊN 100% VỊ TRÍ các đối tượng trên bản vẽ (hỗ trợ Dynamic Block, tự động ATTSYNC, mở khóa layer). |
| 4 | `CRB` | [CRB_CopyRenameBlockV1-5.lsp](CRB_CopyRenameBlockV1-5.lsp) | Copy block đồng thời tự động đổi tên thành block mới độc lập. |
| 5 | `DBC` | [DBC_DBCountV1-1.lsp](DBC_DBCountV1-1.lsp) | Đếm số lượng Dynamic Block theo từng trạng thái tham số (Visibility). |
| 6 | `DBLK` | [DBLK_DeleteBlocksV1-1.lsp](DBLK_DeleteBlocksV1-1.lsp) | Xóa nhanh hàng loạt Block theo tên chỉ định khỏi toàn bộ bản vẽ. |
| 7 | `DSIB` | [DSIB_Delete_Solid_In_Block.lsp](Favorite/DSIB_Delete_Solid_In_Block.lsp) | Quét và xóa sạch các đối tượng Solid / Wipeout ẩn bên trong Block. |
| 8 | `EXPM` | [EXPM_ExplodeM.vlx](EXPM_ExplodeM.vlx) | Phá khối (Explode) các Block cứng đầu: Anonymous block (*U, *E), minser block bị khóa. |
| 9 | `MB` | [MB_MatchBlock.lsp](MB_MatchBlock.lsp) | Sao chép thuộc tính và biến đổi các block đích thành block nguồn (Match Block). |
| 10 | `MU` | [MU_MakeUniqueBlock.lsp](MU_MakeUniqueBlock.lsp) | Tách block được chọn thành định nghĩa block riêng biệt (Make Unique) không làm ảnh hưởng block cũ. |
| 11 | `QB` | [QB_QuickBlock.lsp](QB_QuickBlock.lsp) | Đóng Block nhanh từ các đối tượng chỉ bằng 1 cú click. |
| 12 | `SB` | [SB_SelBlk.lsp](SB_SelBlk.lsp) | Chọn nhanh tất cả các Block có cùng tên trên toàn bộ bản vẽ. |

### <a id="dimension--leader"></a>📁 Dimension & Leader (11 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `AML` | [AML_AlignMLeader.lsp](AML_AlignMLeader.lsp) | Công cụ xử lý kích thước và ghi chú Leader. |
| 2 | `CD` | [CD_CUTDIM.lsp](Favorite/CD_CUTDIM.lsp) | Cắt ngắn chân Dim và căn thẳng hàng các đường gióng kích thước đều nhau. |
| 3 | `CD` | [CD_CUTDIM_Q.lsp](CD_CUTDIM_Q.lsp) | Cắt ngắn chân Dim và căn thẳng hàng các đường gióng kích thước đều nhau. |
| 4 | `CDL` | [CDL_Change_Dim_Layer.lsp](CDL_Change_Dim_Layer.lsp) | Chuyển toàn bộ các đối tượng kích thước về đúng Layer Dim quy chuẩn. |
| 5 | `DM` | [DM_Align_Mleader.lsp](DM_Align_Mleader.lsp) | Gióng hàng các đường Multileader (MLeader) thẳng hàng theo 2 điểm. |
| 6 | `FTD` | [FTD_Scale_Ko_Nhay_Dim.lsp](FTD_Scale_Ko_Nhay_Dim.lsp) | Scale hình vẽ mà giữ nguyên giá trị kích thước Dimension (không bị nhảy số). |
| 7 | `L2M` | [L2M_LeaderToMLeader.lsp](L2M_LeaderToMLeader.lsp) | Chuyển đổi Leader thường thành Multileader (MLeader). |
| 8 | `PL2ML` | [PL2ML_PolylineToMLeader.vlx](PL2ML_PolylineToMLeader.vlx) | Công cụ xử lý kích thước và ghi chú Leader. |
| 9 | `RTD` | [RTD_FilterOutDimTextLeader.lsp](RTD_FilterOutDimTextLeader.lsp) | Công cụ xử lý kích thước và ghi chú Leader. |
| 10 | `SCC` | [SCC_Scale_Giu_Nguyen_Dim.lsp](SCC_Scale_Giu_Nguyen_Dim.lsp) | Scale hình vẽ mà giữ nguyên giá trị kích thước Dimension (không bị nhảy số). |
| 11 | `SLD` | [SLD_SetLayerDim.lsp](SLD_SetLayerDim.lsp) | Chuyển toàn bộ các đối tượng kích thước về đúng Layer Dim quy chuẩn. |

### <a id="text--font"></a>📁 Text & Font (20 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `A2T` | [A2T_Att2Txt.lsp](A2T_Att2Txt.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 2 | `AT` | [AT_AlignTextV1-4.lsp](AT_AlignTextV1-4.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| 3 | `ATC` | [ATC_AlignTextToCurveV1-4.lsp](ATC_AlignTextToCurveV1-4.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| 4 | `CAV` | [CAV_CountAttributeValuesV1-1.lsp](CAV_CountAttributeValuesV1-1.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 5 | `CMA` | [CMA_ConvertMAttribute.lsp](CMA_ConvertMAttribute.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 6 | `COT` | [COT_Convert_Old_Table.lsp](COT_Convert_Old_Table.lsp) | Chuyển đổi bảng kẻ từ Line/Text cũ sang đối tượng AutoCAD Table chuẩn. |
| 7 | `CTS` | [CTS_ChangeTextStyleProps.lsp](CTS_ChangeTextStyleProps.lsp) | Đổi hàng loạt thuộc tính của Text Style (Font, hệ số co dãn, chiều cao). |
| 8 | `CTX` | [CTX_CopySwapTextV1-8.lsp](CTX_CopySwapTextV1-8.lsp) | Sao chép đè hoặc hoán đổi (Swap) nội dung giữa 2 Text bất kỳ. |
| 9 | `CVF` | [CVF_ConvertFont.vlx](CVF_ConvertFont.vlx) | Chuyển đổi bảng mã phông chữ tiếng Việt (TCVN3, VNI sang Unicode). |
| 10 | `DTA` | [DTA_DynamicTextAlignV1-6.lsp](DTA_DynamicTextAlignV1-6.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| 11 | `FF` | [FF_FixFont.lsp](FF_FixFont.lsp) | Sửa lỗi font chữ tiếng Việt, tự động khôi phục font style chuẩn. |
| 12 | `MET` | [MET_EditText.lsp](MET_EditText.lsp) | Sửa nội dung chuỗi Text liên tục bằng cách click chuột. |
| 13 | `MTP` | [MTP_MatchTextProps.lsp](MTP_MatchTextProps.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 14 | `MTS` | [MTS_MergeTextStyle.lsp](MTS_MergeTextStyle.lsp) | Gộp các kiểu Text Style trùng lặp về một kiểu chuẩn duy nhất. |
| 15 | `SLT` | [SLT_SetLayerText.lsp](SLT_SetLayerText.lsp) | Chuyển toàn bộ Text sang đúng Layer quy định cho chữ. |
| 16 | `SRX` | [SRX_SRXTEXT.vlx](SRX_SRXTEXT.vlx) | Tìm kiếm và thay thế Text/MText/Attribute hàng loạt cực mạnh bằng Regex. |
| 17 | `SSETVAL` | [SSETVAL__v100__Select_Block_from_Attribute_Value.lsp](SSETVAL__v100__Select_Block_from_Attribute_Value.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 18 | `T2E` | [T2E_Text2Elev.vlx](T2E_Text2Elev.vlx) | Gán cao độ Z cho điểm/đối tượng từ nội dung Text số. |
| 19 | `T2P` | [T2P_Txt2Pt.lsp](T2P_Txt2Pt.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| 20 | `T2T` | [T2T_Txt2Tag.lsp](T2T_Txt2Tag.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |

### <a id="hatch-mặt-cắt"></a>📁 Hatch (Mặt cắt) (7 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `DH` | [DH_DrawHatch.lsp](DH_DrawHatch.lsp) | Vẽ và tạo nhanh vùng Hatch theo pick điểm. |
| 2 | `H2L` | [H2L_H2LSel.lsp](H2L_H2LSel.lsp) | Chuyển đường bao Hatch thành đường Polyline/Line. |
| 3 | `H2S` | [H2S_Hatch2Solid.lsp](H2S_Hatch2Solid.lsp) | Chuyển nhanh toàn bộ mẫu Hatch đã chọn thành mẫu đặc màu (Solid). |
| 4 | `HB` | [HB_HatchB.lsp](HB_HatchB.lsp) | Tái tạo lại đường biên bao (Boundary) cho Hatch bị mất viền. |
| 5 | `HMA` | [HMA_MatchHatch_hma_hmna.lsp](HMA_MatchHatch_hma_hmna.lsp) | Match thuộc tính Hatch (hoặc match giữ nguyên góc xoay/tỷ lệ). |
| 6 | `MH` | [MH_MergeHatch.lsp](MH_MergeHatch.lsp) | Gộp nhiều vùng Hatch riêng lẻ thành 1 đối tượng Hatch duy nhất. |
| 7 | `SLH` | [SLH_SetLayerHatch.lsp](SLH_SetLayerHatch.lsp) | Chuyển toàn bộ Hatch sang đúng Layer quy định cho Hatch. |

### <a id="polyline--hình-học"></a>📁 Polyline & Hình học (16 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `APO` | [APO_AdvancedPolyOutlineV1-1.lsp](Favorite/APO_AdvancedPolyOutlineV1-1.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| 2 | `C2P` | [C2P_CircleToPolyline.lsp](C2P_CircleToPolyline.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 3 | `CML` | [CML_Change_MLine.lsp](CML_Change_MLine.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 4 | `CNL` | [CNL_ConnectLines.lsp](CNL_ConnectLines.lsp) | Nối các đầu mút đường thẳng chạm vào nhau. |
| 5 | `LWBL` | [LWBL_Lineweight_By_Layer.lsp](LWBL_Lineweight_By_Layer.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 6 | `ML2PL` | [ML2PL_MLines2PLinesV1-1.lsp](ML2PL_MLines2PLinesV1-1.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 7 | `MPL` | [MPL_MPlineV1-1.lsp](MPL_MPlineV1-1.lsp) | Vẽ đường Polyline nhiều đoạn song song. |
| 8 | `OB2WO` | [OB2WO_Object2Wipeout.lsp](Favorite/OB2WO_Object2Wipeout.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 9 | `OLP` | [OLP_OutlineLWPolyline.lsp](OLP_OutlineLWPolyline.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| 10 | `OO` | [OO_OutlineObjectsV1-1.lsp](Favorite/OO_OutlineObjectsV1-1.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| 11 | `P2L` | [P2L_Polyline_To_Leader.lsp](P2L_Polyline_To_Leader.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 12 | `PE` | [PE_PeditTools.lsp](PE_PeditTools.lsp) | Biên tập Polyline nâng cao (Pedit mở rộng & đếm đối tượng). |
| 13 | `PT` | [PT_PolyToolsV1-0.lsp](PT_PolyToolsV1-0.lsp) | Bộ công cụ nâng cao cho Polyline (đảo chiều, nắn góc, lọc đỉnh). |
| 14 | `R2P` | [R2P_Region2Poly.vlx](R2P_Region2Poly.vlx) | Chuyển đổi miền kín (Region) thành đường Polyline (LWPolyline). |
| 15 | `SL` | [SL_Slope_EN4all.lsp](SL_Slope_EN4all.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| 16 | `VPO` | [VPO_VPOutlineV1-3.lsp](VPO_VPOutlineV1-3.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |

### <a id="layer--hiển-thị"></a>📁 Layer & Hiển thị (7 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `BLOCK` | [BLOCK_COUNT.lsp](BLOCK_COUNT.lsp) | Quản lý và điều khiển hiển thị Layer. |
| 2 | `BYL` | [BYL_AllToByLayer.lsp](BYL_AllToByLayer.lsp) | Đưa toàn bộ độ dày nét / màu sắc về ByLayer chuẩn. |
| 3 | `CCL` | [CCL_Change_Color.lsp](CCL_Change_Color.lsp) | Quản lý và điều khiển hiển thị Layer. |
| 4 | `DHL` | [DHL_DelHiddenLayer.lsp](DHL_DelHiddenLayer.lsp) | Xóa sạch toàn bộ các Layer đang bị tắt (Off / Freeze) và đối tượng trong đó. |
| 5 | `LCB` | [LCB_LayerByColor.lsp](LCB_LayerByColor.lsp) | Tự động phân chia và chuyển layer theo màu sắc đối tượng. |
| 6 | `LV-UV` | [LV-UV_LockUnlockViewport.lsp](LV-UV_LockUnlockViewport.lsp) | Khóa nhanh (LV) hoặc mở khóa (UV) khung nhìn Viewport trong layout. |
| 7 | `VIS` | [VIS_HideShow.lsp](VIS_HideShow.lsp) | Ẩn (Hide) các đối tượng được chọn và Hiện lại (Show) khi cần. |

### <a id="in-ấn-tự-động"></a>📁 In ấn tự động (3 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `PKB` | [PKB_Plot_Khung_Ten_A1.lsp](PKB_Plot_Khung_Ten_A1.lsp) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |
| 2 | `PV` | [PV_PlotView_GR.lsp](PV_PlotView_GR.lsp) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |
| 3 | `TPL` | [TPL_Print_Multiple_Sheets.vlx](TPL_Print_Multiple_Sheets.vlx) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |

### <a id="trắc-địa--tọa-độ"></a>📁 Trắc địa & Tọa độ (2 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `TD` | [TD_Lay_Toa_Do_VN2000.vlx](TD_Lay_Toa_Do_VN2000.vlx) | Trích xuất tọa độ VN-2000 và tự động xuất bảng kê tọa độ ranh đất, cọc móng. |
| 2 | `TD2PL` | [TD2PL_TD2PL.lsp](TD2PL_TD2PL.lsp) | Trích xuất tọa độ VN-2000 và tự động xuất bảng kê tọa độ ranh đất, cọc móng. |

### <a id="kiến-trúc---kết-cấu"></a>📁 Kiến trúc - Kết cấu (3 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `CX` | [CX_CuaXoa.lsp](CX_CuaXoa.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |
| 2 | `GAP` | [GAP_CatNetGiao.lsp](GAP_CatNetGiao.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |
| 3 | `NC` | [NC_NetCat.lsp](NC_NetCat.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |

### <a id="đánh-số-tự-động"></a>📁 Đánh số tự động (1 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `NINC` | [NINC_NumIncV3-3.lsp](NINC_NumIncV3-3.lsp) | Đánh số thứ tự tự động tăng dần (Number Increment) cho Text/Block. |

### <a id="dọn-dẹp--tối-ưu"></a>📁 Dọn dẹp & Tối ưu (3 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `APU` | [APU_AutoPurge_AllDrawings.lsp](APU_AutoPurge_AllDrawings.lsp) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |
| 2 | `AV` | [AV_AutoCAD_AntiVirus_Protection.fas](AV_AutoCAD_AntiVirus_Protection.fas) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |
| 3 | `PDI` | [PDI_PurgeDictionaryItems.fas](PDI_PurgeDictionaryItems.fas) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |

### <a id="hình-học-2d-3d"></a>📁 Hình học 2D/3D (1 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `FLAT` | [FLAT_Dua_Cao_Do_Z_Ve_0.lsp](FLAT_Dua_Cao_Do_Z_Ve_0.lsp) | Đưa toàn bộ cao độ Z của mọi đối tượng về mặt phẳng Z=0 phẳng tuyệt đối. |

### <a id="tiện-ích-vẽ-nhanh"></a>📁 Tiện ích vẽ nhanh (3 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `BFIND` | [BFIND_BFindV2-0.lsp](BFIND_BFindV2-0.lsp) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |
| 2 | `CS` | [CS_CreateSimilar.lsp](Favorite/CS_CreateSimilar.lsp) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |
| 3 | `SBB` | [SBB_ScaleBB.vlx](SBB_ScaleBB.vlx) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |

### <a id="tiện-ích-khác"></a>📁 Tiện ích khác (34 tiện ích)

| STT | Phím Tắt / Lệnh | Tên File Lisp | Mô Tả Tính Năng |
| :---: | :---: | :--- | :--- |
| 1 | `AF` | [AF_LengthAreaFieldV1-3.lsp](AF_LengthAreaFieldV1-3.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 2 | `BL-TL` | [BL-TL_LispTatLop.lsp](BL-TL_LispTatLop.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 3 | `BOX` | [BOX_BoxObj.lsp](BOX_BoxObj.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 4 | `C2E` | [C2E_CircleToEllipse.lsp](C2E_CircleToEllipse.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 5 | `C2L` | [C2L_Copy2LayoutsV1-1.lsp](C2L_Copy2LayoutsV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 6 | `CFU` | [CFU_Chuyen unicode.lsp](CFU_Chuyen%20unicode.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 7 | `CKC` | [CKC_ChenKhoangCach.lsp](CKC_ChenKhoangCach.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 8 | `COUNT` | [COUNT_CountV1-5.lsp](COUNT_CountV1-5.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 9 | `CPS` | [CPS_CopyGiaSo.lsp](CPS_CopyGiaSo.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 10 | `CS` | [CS_ChainSelV1-1.lsp](Favorite/CS_ChainSelV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 11 | `D1` | [D1_Lisp_Cua.lsp](D1_Lisp_Cua.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 12 | `DF` | [DF_CopyOffset_DF.lsp](DF_CopyOffset_DF.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 13 | `DO` | [DO_DynOffV2-1.lsp](DO_DynOffV2-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 14 | `FO` | [FO_FieldObjectsV1-1.lsp](FO_FieldObjectsV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 15 | `FOO` | [FOO_Foo.lsp](FOO_Foo.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 16 | `GG` | [GG_gg.lsp](GG_gg.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 17 | `HA` | [HA_ha1_ha2.lsp](HA_ha1_ha2.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 18 | `IST` | [IST_ist.lsp](IST_ist.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 19 | `LCON` | [LCON_LispConlection.vlx](LCON_LispConlection.vlx) | Tiện ích biên tập bản vẽ AutoCAD. |
| 20 | `LISP` | [edate.scr](edate.scr) | Tiện ích biên tập bản vẽ AutoCAD. |
| 21 | `MM` | [MM_MakeMore.lsp](MM_MakeMore.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 22 | `NPL` | [NPL_NoiPL.lsp](NPL_NoiPL.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 23 | `PTM` | [PTM_PtManagerV2-4.lsp](PTM_PtManagerV2-4.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 24 | `RLTF` | [RLTF_RLTF.lsp](RLTF_RLTF.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 25 | `RO` | [RO_XoayGocNhanh_Lisp3.lsp](RO_XoayGocNhanh_Lisp3.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 26 | `RSC` | [RSC_Reset_Scale.lsp](RSC_Reset_Scale.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 27 | `SPIN` | [SPIN_SPIN.lsp](SPIN_SPIN.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 28 | `SSD` | [SSD_SSD.lsp](SSD_SSD.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 29 | `STT` | [STT_stt.lsp](STT_stt.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 30 | `TH` | [TH_Lisp_Cad_Tong_Hop.lsp](TH_Lisp_Cad_Tong_Hop.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 31 | `TKH` | [TKH_tkh_do_ha.lsp](TKH_tkh_do_ha.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 32 | `TKK` | [TKK_tkk.lsp](TKK_tkk.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 33 | `TL` | [TL_TinhChieuDai_tl.lsp](TL_TinhChieuDai_tl.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| 34 | `XR` | [XR_XrefRename.lsp](XR_XrefRename.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
