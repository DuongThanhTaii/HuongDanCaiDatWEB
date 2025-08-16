import { useEffect, useState } from "react";
import axios from "axios";
import "../css/reset.css";
import "../css/menu.css";
import { useModalContext } from "../hook/ModalContext";

function LichSuDangKy() {
  const { openNotify } = useModalContext();

  const [lichSu, setLichSu] = useState([]);

  useEffect(() => {
    axios
      .get("http://localhost:3000/api/lich-su-dang-ky", {
        headers: {
          Authorization: `Bearer ${localStorage.getItem("token")}`,
        },
      })
      .then((res) => {
        if (res.data.success) {
          setLichSu(res.data.data);
        } else {
          openNotify("Không lấy được dữ liệu lịch sử", "error");
        }
      })
      .catch(() => openNotify("Lỗi khi lấy lịch sử đăng ký", "error"));
  }, []);

  return (
    <section className="main__body">
      <div className="body__title">
        <p className="body__title-text">LỊCH SỬ ĐĂNG KÝ HỌC PHẦN</p>
      </div>
      <div className="body__inner">
        <table className="table">
          <thead>
            <tr>
              <th>STT</th>
              <th>Thao tác</th>
              <th>Mã HP</th>
              <th>Tên HP</th>
              <th>STC</th>
              <th>Thao tác bởi</th>
              <th>Vào ngày</th>
            </tr>
          </thead>
          <tbody>
            {lichSu.map((item, index) => (
              <tr
                key={item.id}
                className={
                  item.trang_thai_text === "Đã hủy" ? "row-cancelled" : ""
                }
              >
                <td>{index + 1}</td>
                <td>{item.trang_thai_text}</td>
                <td>{item.ma_mon}</td>
                <td>{item.ten_mon}</td>
                <td>{item.so_tin_chi}</td>
                <td>{item.ma_so_sinh_vien || "Sinh viên"}</td>
                <td>{new Date(item.ngay_dang_ky).toLocaleString("vi-VN")}</td>
              </tr>
            ))}
            {lichSu.length === 0 && (
              <tr>
                <td colSpan="7" style={{ textAlign: "center" }}>
                  Không có dữ liệu.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </section>
  );
}

export default LichSuDangKy;
