import { ScanDto } from './dto/scan.dto';
export declare class ScanService {
    processScan(dto: ScanDto): {
        success: boolean;
        message: string;
        received: ScanDto;
        processedAt: string;
    };
}
