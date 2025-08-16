// import { useState } from "react";
// import ConfirmModal from "./ConfirmModal";
// import NotifyModal from "./NotifyModal";

// export default function useModal() {
//   // State cho Confirm Modal
//   const [showConfirmModal, setShowConfirmModal] = useState(false);
//   const [confirmMessage, setConfirmMessage] = useState("");
//   const [onConfirm, setOnConfirm] = useState(() => {});

//   // State cho Notify Modal
//   const [showNotifyModal, setShowNotifyModal] = useState(false);
//   const [notifyMessage, setNotifyMessage] = useState("");
//   const [notifyType, setNotifyType] = useState("success");

//   // Hàm mở Confirm Modal
//   const openConfirm = (message, onOk) => {
//     setConfirmMessage(message);
//     setOnConfirm(() => onOk);
//     setShowConfirmModal(true);
//   };

//   // Hàm mở Notify Modal
//   const openNotify = (message, type = "success") => {
//     setNotifyMessage(message);
//     setNotifyType(type);
//     setShowNotifyModal(true);
//   };

//   // JSX chứa modal, chỉ cần render 1 lần
//   const ModalUI = (
//     <>
//       {showConfirmModal && (
//         <ConfirmModal
//           message={confirmMessage}
//           onCancel={() => setShowConfirmModal(false)}
//           onOk={onConfirm}
//         />
//       )}

//       {showNotifyModal && (
//         <NotifyModal
//           message={notifyMessage}
//           type={notifyType}
//           onClose={() => setShowNotifyModal(false)}
//         />
//       )}
//     </>
//   );

//   return { openConfirm, openNotify, ModalUI };
// }
