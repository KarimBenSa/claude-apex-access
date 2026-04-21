/**
 * This class is Helper class for field and string manipulation.
 * @autor Craig Steen
 * Created: August 14, 2013
 */
public class AdPoint_FieldHelper {

/**
 * Method to split an SF street address into individual rows.
 * @see              		AdPoint_FieldHelper.cls
 * @param     	textArea	String
 * @param     	rowNum		Integer
 * @return     	retVal		String
 */
	public static string getLineFromTextArea(string textArea, integer rowNum){
		string retVal = '';
		
		if (textArea == null) return retVal;
		
		string[] splitStrings = textArea.split('\\n');
		
		try{
		 	if (splitStrings.Size() >= rowNum)
		 		retVal = splitStrings[rowNum - 1];
		}catch (Exception ex){
			retVal = '';
		}
		return retVal; 
	}
}