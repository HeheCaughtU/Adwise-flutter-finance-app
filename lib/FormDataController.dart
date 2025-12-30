import 'package:get/get.dart';

class FormDataController extends GetxController {
  // Step progress tracking (Dynamic progress control)
  var currentStep = 1.obs; // Starts at step 1

  // Form 1 Data (Applicant Details)
  var distributorArn = ''.obs;
  var euin = ''.obs;
  var firstApplicantName = ''.obs;
  var firstApplicantPan = ''.obs;
  var secondApplicantName = ''.obs;
  var secondApplicantPan = ''.obs;
  var thirdApplicantName = ''.obs;
  var thirdApplicantPan = ''.obs;

  // Form 2 Data (Bank details, etc.)
  var date = ''.obs;
  var bankAccountNumber = ''.obs;
  var bankName = ''.obs;
  var ifsc = ''.obs;
  var micr = ''.obs;
  var phoneNumber = ''.obs;
  var email = ''.obs;
  var fromDate = ''.obs;
  var toDate = ''.obs;
  var amount = ''.obs;
  var amountInWords = ''.obs;

  var soleApplicantName = ''.obs;
  var secondApplicantBankName = ''.obs;
  var thirdApplicantBankName = ''.obs;

  // Form 3 Data (SIP details)
  var schemeName = ''.obs;
  var sipAmount = ''.obs;
  var otherAmount = ''.obs;
  var sipDate = ''.obs;
  var sipFrom = ''.obs;
  var form3BankName = ''.obs;
  var form3BankAccountNumber = ''.obs;

  // Cheque Image (uploaded cheque and cropped signature)
  var chequeImageUrl = ''.obs;           // Full cheque image URL
  var croppedSignatureImageUrl = ''.obs;  // Cropped signature image URL (extracted from cheque)

  // -----------------
  // Progress Tracking Methods
  // -----------------
  void goToNextStep() {
    if (currentStep.value < 4) {
      currentStep.value++;
    }
  }

  void goToPreviousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  void resetProgress() {
    currentStep.value = 1;
  }

  // -----------------
  // Cheque Image Update Method (Called After Upload)
  // -----------------
  void updateChequeAndSignature({
    required String chequeUrl,
    required String signatureUrl,
  }) {
    chequeImageUrl.value = chequeUrl;
    croppedSignatureImageUrl.value = signatureUrl;
  }

  // -----------------
  // Existing Form Update Methods
  // -----------------
  void updateForm1Data({
    String? distributorArn,
    String? euin,
    String? firstApplicantName,
    String? firstApplicantPan,
    String? secondApplicantName,
    String? secondApplicantPan,
    String? thirdApplicantName,
    String? thirdApplicantPan,
  }) {
    if (distributorArn != null) this.distributorArn.value = distributorArn;
    if (euin != null) this.euin.value = euin;
    if (firstApplicantName != null) this.firstApplicantName.value = firstApplicantName;
    if (firstApplicantPan != null) this.firstApplicantPan.value = firstApplicantPan;
    if (secondApplicantName != null) this.secondApplicantName.value = secondApplicantName;
    if (secondApplicantPan != null) this.secondApplicantPan.value = secondApplicantPan;
    if (thirdApplicantName != null) this.thirdApplicantName.value = thirdApplicantName;
    if (thirdApplicantPan != null) this.thirdApplicantPan.value = thirdApplicantPan;
  }

  void updateForm2Data({
    String? date,
    String? bankAccountNumber,
    String? bankName,
    String? ifsc,
    String? micr,
    String? phoneNumber,
    String? email,
    String? fromDate,
    String? toDate,
    String? amount,
    String? amountInWords,
    String? soleApplicantName,
    String? secondApplicantBankName,
    String? thirdApplicantBankName,
  }) {
    if (date != null) this.date.value = date;
    if (bankAccountNumber != null) this.bankAccountNumber.value = bankAccountNumber;
    if (bankName != null) this.bankName.value = bankName;
    if (ifsc != null) this.ifsc.value = ifsc;
    if (micr != null) this.micr.value = micr;
    if (phoneNumber != null) this.phoneNumber.value = phoneNumber;
    if (email != null) this.email.value = email;
    if (fromDate != null) this.fromDate.value = fromDate;
    if (toDate != null) this.toDate.value = toDate;
    if (amount != null) this.amount.value = amount;
    if (amountInWords != null) this.amountInWords.value = amountInWords;

    if (soleApplicantName != null) this.soleApplicantName.value = soleApplicantName;
    if (secondApplicantBankName != null) this.secondApplicantBankName.value = secondApplicantBankName;
    if (thirdApplicantBankName != null) this.thirdApplicantBankName.value = thirdApplicantBankName;
  }

  void updateForm3Data({
    String? schemeName,
    String? sipAmount,
    String? otherAmount,
    String? sipDate,
    String? sipFrom,
    String? bankName,
    String? bankAccountNumber,
  }) {
    if (schemeName != null) this.schemeName.value = schemeName;
    if (sipAmount != null) this.sipAmount.value = sipAmount;
    if (otherAmount != null) this.otherAmount.value = otherAmount;
    if (sipDate != null) this.sipDate.value = sipDate;
    if (sipFrom != null) this.sipFrom.value = sipFrom;
    if (bankName != null) this.form3BankName.value = bankName;
    if (bankAccountNumber != null) this.form3BankAccountNumber.value = bankAccountNumber;
  }

  void resetAllFormData() {
    // Reset progress
    resetProgress();

    // Clear applicant details
    distributorArn.value = '';
    euin.value = '';
    firstApplicantName.value = '';
    firstApplicantPan.value = '';
    secondApplicantName.value = '';
    secondApplicantPan.value = '';
    thirdApplicantName.value = '';
    thirdApplicantPan.value = '';

    // Clear bank details
    date.value = '';
    bankAccountNumber.value = '';
    bankName.value = '';
    ifsc.value = '';
    micr.value = '';
    phoneNumber.value = '';
    email.value = '';
    fromDate.value = '';
    toDate.value = '';
    amount.value = '';
    amountInWords.value = '';

    soleApplicantName.value = '';
    secondApplicantBankName.value = '';
    thirdApplicantBankName.value = '';

    // Clear SIP details
    schemeName.value = '';
    sipAmount.value = '';
    otherAmount.value = '';
    sipDate.value = '';
    sipFrom.value = '';
    form3BankName.value = '';
    form3BankAccountNumber.value = '';

    // Clear cheque and signature URLs
    chequeImageUrl.value = '';
    croppedSignatureImageUrl.value = '';

    // Notify GetX UI update
    update();
  }

}
