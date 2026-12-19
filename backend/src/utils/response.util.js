const sendResponse = (res, statusCode, success, message, data = null) => {
  const responseObj = {
    success,
    message,
  };
  if (data !== null && data !== undefined) {
    responseObj.data = data;
  }
  return res.status(statusCode).json(responseObj);
};

module.exports = {
  sendResponse,
};
