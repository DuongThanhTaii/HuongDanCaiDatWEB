import { useEffect, useState } from "react";
import axios from "axios";
import "../css/reset.css";
import "../css/menu.css";
import { useModalContext } from "../hook/ModalContext";
import Fuse from "fuse.js";

function DuyetHocPhan() {
  const { openNotify } = useModalContext();

  const [dsDeXuat, setDsDeXuat] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [vaiTro, setVaiTro] = useState("");

  // States mới cho chức năng tìm kiếm
  const [filteredDsDeXuat, setFilteredDsDeXuat] = useState([]);
  const [searchQuery, setSearchQuery] = useState("");

  // Cấu hình Fuse.js
  const fuseOptions = {
    keys: ["ma_mon", "ten_mon", "ten_giang_vien"],
    threshold: 0.3,
  };
  const fuse = new Fuse(dsDeXuat, fuseOptions);

  const fetchData = async () => {
    setLoading(true);
    try {
      const res = await axios.get(
        "http://localhost:3000/api/de-xuat-hoc-phan",
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );
      const data = res.data.de_xuat || res.data;
      setDsDeXuat(data);
      setFilteredDsDeXuat(data); // Cập nhật cả filteredDsDeXuat
      setVaiTro(res.data.loai_tai_khoan || res.data.vai_tro || "");
    } catch (err) {
      setError("Lỗi tải dữ liệu");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  // Hàm tìm kiếm
  const handleSearch = (e) => {
    e.preventDefault(); // Ngăn chặn reload trang
    if (!searchQuery.trim()) {
      setFilteredDsDeXuat(dsDeXuat);
    } else {
      const result = fuse.search(searchQuery).map((r) => r.item);
      setFilteredDsDeXuat(result);
    }
  };

  const handleAction = async (id, hanhDong) => {
    try {
      await axios.put(
        `http://localhost:3000/api/de-xuat-hoc-phan/${id}/approve`,
        {
          action: hanhDong === "duyet" ? "approve" : "reject",
        },
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );
      fetchData();
    } catch (err) {
      openNotify("Thao tác thất bại", "error");
    }
  };

  const handleBulkAction = async (hanhDong) => {
    const ids = dsDeXuat.map((dx) => dx.id);
    try {
      await axios.post(
        "http://localhost:3000/api/de-xuat-hoc-phan/bulk-update",
        {
          ids,
          hanhDong, // "duyet" hoặc "tu_choi"
        },
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );
      fetchData();
    } catch (err) {
      openNotify("Không thể cập nhật hàng loạt", "error");
    }
  };

  const hienThiTrangThai = (trangThai) => {
    switch (trangThai) {
      case "cho_duyet":
        return "Chờ trưởng khoa duyệt";
      case "truong_khoa_duyet":
        return "Chờ PĐT duyệt";
      case "pdt_duyet":
        return "PĐT đã duyệt";
      case "tu_choi":
        return "Đã từ chối";
      default:
        return trangThai;
    }
  };

  const disableButton = (trangThai) => {
    if (vaiTro === "truong_khoa" && trangThai !== "cho_duyet") return true;
    if (vaiTro === "phong_dao_tao" && trangThai !== "truong_khoa_duyet")
      return true;
    return false;
  };

  if (loading) return <p>Đang tải dữ liệu...</p>;
  if (error) return <p>{error}</p>;

  return (
    <section className="main__body">
      <div className="body__title">
        <p className="body__title-text">DUYỆT DANH SÁCH HỌC PHẦN</p>
      </div>
      <div className="body__inner">
        {/* Form tìm kiếm */}
        <form className="search-form" onSubmit={handleSearch}>
          <div className="form__group form__group__ctt w350">
            <input
              className="form__input"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Nhập mã, tên học phần, hoặc tên giảng viên"
            />
            {/* <label className="form__floating-label top__21">Tìm kiếm</label> */}
          </div>
          <button type="submit" className="form__button">
            <span className="navbar__link-icon">
              <svg
                xmlns="http://www.w3.org/2000/svg"
                width="20"
                height="21"
                viewBox="0 0 20 21"
                fill="none"
              >
                <path
                  fillRule="evenodd"
                  clipRule="evenodd"
                  d="M8 4.45999C6.93913 4.45999 5.92172 4.88142 5.17157 5.63157C4.42143 6.38171 4 7.39913 4 8.45999C4 9.52086 4.42143 10.5383 5.17157 11.2884C5.92172 12.0386 6.93913 12.46 8 12.46C9.06087 12.46 10.0783 12.0386 10.8284 11.2884C11.5786 10.5383 12 9.52086 12 8.45999C12 7.39913 11.5786 6.38171 10.8284 5.63157C10.0783 4.88142 9.06087 4.45999 8 4.45999ZM2 8.45999C1.99988 7.5157 2.22264 6.58471 2.65017 5.74274C3.0777 4.90077 3.69792 4.17159 4.4604 3.61452C5.22287 3.05745 6.10606 2.68821 7.03815 2.53683C7.97023 2.38545 8.92488 2.45621 9.82446 2.74335C10.724 3.03048 11.5432 3.5259 12.2152 4.18929C12.8872 4.85268 13.3931 5.66533 13.6919 6.56113C13.9906 7.45693 14.0737 8.41059 13.9343 9.34455C13.795 10.2785 13.4372 11.1664 12.89 11.936L17.707 16.753C17.8892 16.9416 17.99 17.1942 17.9877 17.4564C17.9854 17.7186 17.8802 17.9694 17.6948 18.1548C17.5094 18.3402 17.2586 18.4454 16.9964 18.4477C16.7342 18.4499 16.4816 18.3492 16.293 18.167L11.477 13.351C10.5794 13.9893 9.52335 14.3682 8.42468 14.4461C7.326 14.5241 6.22707 14.2981 5.2483 13.793C4.26953 13.2878 3.44869 12.523 2.87572 11.5823C2.30276 10.6417 1.99979 9.56143 2 8.45999Z"
                  fill="currentColor"
                />
              </svg>
            </span>{" "}
            Tìm kiếm
          </button>
        </form>

        <table className="table table__duyethp">
          <thead>
            <tr>
              <th>STT</th>
              <th>Mã HP</th>
              <th>Tên HP</th>
              <th>STC</th>
              <th>Giảng viên</th>
              <th>Trạng thái</th>
              {vaiTro !== "tro_ly_khoa" && <th>Thao tác</th>}
            </tr>
          </thead>
          <tbody>
            {/* Sử dụng filteredDsDeXuat thay vì dsDeXuat */}
            {filteredDsDeXuat.map((dx, index) => (
              <tr key={dx.id}>
                <td>{index + 1}</td>
                <td>{dx.ma_mon}</td>
                <td>{dx.ten_mon}</td>
                <td>{dx.so_tin_chi}</td>
                <td>{dx.ten_giang_vien || "-"}</td>
                <td>{hienThiTrangThai(dx.trang_thai)}</td>
                {vaiTro !== "tro_ly_khoa" && (
                  <td>
                    <button
                      className="btn__chung w50__h20 mr_10"
                      onClick={() => handleAction(dx.id, "duyet")}
                      disabled={disableButton(dx.trang_thai)}
                    >
                      Duyệt
                    </button>
                    <button
                      className="btn__cancel w50__h20"
                      onClick={() => handleAction(dx.id, "tu_choi")}
                      disabled={disableButton(dx.trang_thai)}
                    >
                      Từ chối
                    </button>
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>

        {vaiTro !== "tro_ly_khoa" && (
          <div style={{ marginTop: "1rem" }}>
            <button
              className="btn__chung mr_20"
              onClick={() => handleBulkAction("duyet")}
            >
              Duyệt tất cả
            </button>
            <button
              className="btn__cancel"
              onClick={() => handleBulkAction("tu_choi")}
            >
              Từ chối tất cả
            </button>
          </div>
        )}
      </div>
    </section>
  );
}

export default DuyetHocPhan;
