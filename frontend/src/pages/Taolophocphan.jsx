import { useEffect, useState } from "react";
import axios from "axios";
import "../css/reset.css";
import "../css/menu.css";
import { useModalContext } from "../hook/ModalContext";
import Fuse from "fuse.js";

function TaoLopHocPhan() {
  const { openNotify } = useModalContext();

  const [currentPage, setCurrentPage] = useState(1);
  const itemsPerPage = 50;

  const [list, setList] = useState([]);
  const [filtered, setFiltered] = useState([]);
  const [searchType, setSearchType] = useState("maHocPhan");
  const [searchQuery, setSearchQuery] = useState("");
  const [selected, setSelected] = useState({});

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    try {
      const res = await axios.get(
        "http://localhost:3000/api/pdt/tao-lop-hoc-phan/danh-sach",
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );
      setList(res.data);
      setFiltered(res.data);
    } catch (error) {
      openNotify("Lỗi tải dữ liệu", "error");
    }
  };

  const fuseOptions = {
    keys: ["ma_mon", "ten_mon", "hoc_ky", "so_tin_chi", "ten_giang_vien"], // các trường muốn tìm
    threshold: 0.3, // Độ gần đúng (0 = chính xác, 1 = lỏng lẻo)
  };

  const fuse = new Fuse(list, fuseOptions);

  // Hàm search mới
  const handleSearch = (e) => {
    if (e) e.preventDefault();
    if (!searchQuery.trim()) {
      setFiltered(list);
    } else {
      const result = fuse.search(searchQuery).map((r) => r.item);
      setFiltered(result);
    }
    setCurrentPage(1);
  };

  const handleChange = (id, field, value) => {
    setSelected((prev) => ({
      ...prev,
      [id]: {
        ...prev[id],
        [field]: value,
      },
    }));
  };

  const handleCheck = (id) => {
    setSelected((prev) => {
      const newState = { ...prev };
      if (newState[id]) {
        delete newState[id];
      } else {
        newState[id] = {
          soLuongLop: "",
          tietBatDau: "",
          tietKetThuc: "",
          soTietMoiBuoi: "",
          tongSoTiet: "",
          ngayBatDau: "",
          ngayKetThuc: "",
          ngayHoc: [],
          phongHoc: "",
        };
      }
      return newState;
    });
  };

  const handleSubmit = async () => {
    const danhSachLop = Object.entries(selected).map(([hocPhanId, data]) => {
      const giangVienId =
        list.find((hp) => hp.hoc_phan_id === hocPhanId)?.giang_vien_id || null;
      return {
        hocPhanId,
        giangVienId,
        ...data,
      };
    });

    try {
      await axios.post(
        "http://localhost:3000/api/pdt/tao-lop-hoc-phan",
        { danhSachLop },
        {
          headers: {
            Authorization: `Bearer ${localStorage.getItem("token")}`,
          },
        }
      );
      openNotify("Tạo lớp học phần thành công", "success");
      setSelected({});
      fetchData();
    } catch (error) {
      openNotify("Lỗi tạo lớp học phần", "error");
    }
  };

  const startIndex = (currentPage - 1) * itemsPerPage;
  const endIndex = startIndex + itemsPerPage;
  const currentData = filtered.slice(startIndex, endIndex);

  const totalPages = Math.ceil(filtered.length / itemsPerPage);

  return (
    <section className="main__body">
      <div className="body__title">
        <p className="body__title-text">TẠO LỚP HỌC PHẦN</p>
      </div>
      <div className="body__inner">
        <form className="search-form" onSubmit={handleSearch}>
          <div className="form__group form__group__ctt w350">
            <input
              className="form__input"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Nhập mã, tên học phần, học kỳ, tín chỉ, .."
            />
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

        <table className="table">
          <thead>
            <tr>
              <th>Chọn</th>
              <th>Mã HP</th>
              <th>Tên HP</th>
              <th>STC</th>
              <th>Số SV</th>
              <th>Giảng viên</th>
              <th>Số lớp</th>
              <th>Tiết BD</th>
              <th>Tiết KT</th>
              <th>Số tiết/buổi</th>
              <th>Tổng tiết</th>
              <th>Phòng học</th>
              <th>Ngày học</th>
              <th>Ngày bắt đầu</th>
              <th>Ngày kết thúc</th>
            </tr>
          </thead>
          <tbody>
            {currentData.map((hp, index) => (
              <tr key={hp.hoc_phan_id || index}>
                <td>
                  <input
                    type="checkbox"
                    checked={!!selected[hp.hoc_phan_id]}
                    onChange={() => handleCheck(hp.hoc_phan_id)}
                  />
                </td>
                <td>{hp.ma_mon}</td>
                <td>{hp.ten_mon}</td>
                <td>{hp.so_tin_chi}</td>
                <td>{hp.so_luong_sv}</td>
                <td>{hp.ten_giang_vien || ""}</td>
                <td>
                  <input
                    className="w__48"
                    type="number"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.soLuongLop || ""}
                    onChange={(e) =>
                      handleChange(hp.hoc_phan_id, "soLuongLop", e.target.value)
                    }
                  />
                </td>
                <td>
                  <input
                    className="w__48"
                    type="number"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.tietBatDau || ""}
                    onChange={(e) =>
                      handleChange(hp.hoc_phan_id, "tietBatDau", e.target.value)
                    }
                  />
                </td>
                <td>
                  <input
                    className="w__48"
                    type="number"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.tietKetThuc || ""}
                    onChange={(e) =>
                      handleChange(
                        hp.hoc_phan_id,
                        "tietKetThuc",
                        e.target.value
                      )
                    }
                  />
                </td>
                <td>
                  <input
                    className="w__48"
                    type="number"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.soTietMoiBuoi || ""}
                    onChange={(e) =>
                      handleChange(
                        hp.hoc_phan_id,
                        "soTietMoiBuoi",
                        e.target.value
                      )
                    }
                  />
                </td>
                <td>
                  <input
                    className="w__48"
                    type="number"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.tongSoTiet || ""}
                    onChange={(e) =>
                      handleChange(hp.hoc_phan_id, "tongSoTiet", e.target.value)
                    }
                  />
                </td>
                <td>
                  <input
                    className="w__48"
                    type="text"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.phongHoc || ""}
                    onChange={(e) =>
                      handleChange(hp.hoc_phan_id, "phongHoc", e.target.value)
                    }
                  />
                </td>

                <td>
                  {["2", "3", "4", "5", "6", "7"].map((thu) => (
                    <label key={thu} style={{ marginRight: "4px" }}>
                      <input
                        type="checkbox"
                        disabled={!selected[hp.hoc_phan_id]}
                        checked={
                          selected[hp.hoc_phan_id]?.ngayHoc?.includes(thu) ||
                          false
                        }
                        onChange={(e) => {
                          const checked = e.target.checked;
                          const current =
                            selected[hp.hoc_phan_id]?.ngayHoc || [];
                          const updated = checked
                            ? [...current, thu]
                            : current.filter((t) => t !== thu);
                          handleChange(hp.hoc_phan_id, "ngayHoc", updated);
                        }}
                      />
                      Thứ {thu}
                    </label>
                  ))}
                </td>

                <td>
                  <input
                    type="date"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.ngayBatDau || ""}
                    onChange={(e) =>
                      handleChange(hp.hoc_phan_id, "ngayBatDau", e.target.value)
                    }
                  />
                </td>
                <td>
                  <input
                    type="date"
                    disabled={!selected[hp.hoc_phan_id]}
                    value={selected[hp.hoc_phan_id]?.ngayKetThuc || ""}
                    onChange={(e) =>
                      handleChange(
                        hp.hoc_phan_id,
                        "ngayKetThuc",
                        e.target.value
                      )
                    }
                  />
                </td>
              </tr>
            ))}
          </tbody>
        </table>

        <div style={{ marginTop: "1rem" }}>
          <button className="btn__chung " onClick={handleSubmit}>
            Tạo
          </button>
        </div>
      </div>

      <div style={{ display: "flex", justifyContent: "center", marginTop: 16 }}>
        {Array.from({ length: totalPages }, (_, i) => (
          <button
            key={i}
            onClick={() => setCurrentPage(i + 1)}
            style={{
              margin: "-15px 4px",
              padding: "3px 12px",
              borderRadius: 4,
              border: "1px solid #ccc",
              background: currentPage === i + 1 ? "#0c4874" : "#fff",
              color: currentPage === i + 1 ? "#fff" : "#000",
              cursor: "pointer",
            }}
          >
            {i + 1}
          </button>
        ))}
      </div>
    </section>
  );
}

export default TaoLopHocPhan;
