import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import axios from "axios";
import "../css/reset.css";
import "../css/menu.css";

function ThongKeLopHocPhan() {
  const [dsLop, setDsLop] = useState([]);
  const [search, setSearch] = useState("");
  const navigate = useNavigate();

  useEffect(() => {
    axios
      .get("http://localhost:3000/api/thong-ke-lop-hoc-phan")
      .then((res) => setDsLop(res.data));
  }, []);

  const normalize = (str) =>
    str
      ?.toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "");

  const filtered = dsLop.filter((item) => {
    const keyword = normalize(search);
    return (
      normalize(item.ma_lop || "").includes(keyword) ||
      normalize(item.ten_hoc_phan || "").includes(keyword) ||
      normalize(item.ten_giang_vien || "").includes(keyword) ||
      normalize(item.phong_hoc || "").includes(keyword) ||
      normalize(item.dia_diem || "").includes(keyword)
    );
  });

  return (
    <section className="main__body">
      <div className="body__title">
        <p className="body__title-text">THỐNG KÊ</p>
      </div>
      <div className="body__inner">
        <fieldset className="fieldset__thongke">
          <legend>Tổng: {filtered.length} lớp học phần</legend>

          <div className="form__group form__group__quanly left__120">
            <input
              type="text"
              className="form__input"
              placeholder="Tìm kiếm"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              required
            />
          </div>

          <table className="table table_quanly tr__hover">
            <thead>
              <tr>
                <th>STT</th>
                <th>Mã LHP</th>
                <th>Tên HP</th>
                <th>Giảng viên</th>
                <th>Sỉ số tối đa</th>
                <th>Sỉ số</th>
                <th>Phòng học</th>
                <th>Ngày học</th>
                <th>Giờ học</th>
                <th>Ngày bắt đầu</th>
                <th>Ngày kết thúc</th>
                <th>Tổng số tiết</th>
                <th>Địa điểm</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((lhp, index) => (
                <tr
                  key={lhp.id}
                  onClick={() => navigate(`/pdt/thong-ke/${lhp.id}`)}
                  style={{ cursor: "pointer" }}
                >
                  <td>{index + 1}</td>
                  <td>{lhp.ma_lop}</td>
                  <td>{lhp.ten_hoc_phan}</td>
                  <td>{lhp.ten_giang_vien}</td>
                  <td>{lhp.so_luong_toi_da}</td>
                  <td>{lhp.so_luong_hien_tai}</td>
                  <td>{lhp.phong_hoc}</td>
                  <td>{lhp.ngay_hoc?.join(", ")}</td>
                  <td>{lhp.gio_hoc}</td>
                  <td>{lhp.ngay_bat_dau}</td>
                  <td>{lhp.ngay_ket_thuc}</td>
                  <td>{lhp.tong_so_tiet}</td>
                  <td>{lhp.dia_diem || "ADV"}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </fieldset>
      </div>
    </section>
  );
}

export default ThongKeLopHocPhan;
